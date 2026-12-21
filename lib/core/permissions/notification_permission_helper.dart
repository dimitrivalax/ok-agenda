// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/permissions/permission_dialogs.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Requests OS notification permission just-in-time when the user creates or
/// enables a reminder (event, task, or note), following `09-SPEC-TRANSVERSAL.md`.
///
/// - If notifications are disabled in app settings, does nothing.
/// - If OS permission is already granted, returns immediately without UI.
/// - If OS permission is denied, presents the rationale dialog before the OS prompt.
/// - If permanently denied, shows a non-blocking SnackBar offering to open OS
///   settings so saving the reminder is never blocked.
Future<void> ensureNotificationPermissionForReminder(
  BuildContext context,
  WidgetRef ref,
) async {
  final settings = await ref.read(settingsRepositoryProvider).getSettings();
  if (!settings.notificationsEnabled || !context.mounted) {
    return;
  }

  final permissionService = ref.read(permissionServiceProvider);
  final result = await permissionService.requestJustInTime(
    AppPermissionType.notifications,
    onRationale: (permission) {
      if (!context.mounted) {
        return Future<bool>.value(false);
      }
      return showPermissionRationaleDialog(context, permission);
    },
  );

  if (!context.mounted) {
    return;
  }

  if (result.shouldOpenSettings) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.permissionNotificationsDeniedFallback),
          action: SnackBarAction(
            label: l10n.permissionOpenSettings,
            onPressed: () {
              permissionService.openSystemSettings();
            },
          ),
        ),
      );
  }
}
