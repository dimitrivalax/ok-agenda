// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Displays a clear just-in-time rationale dialog BEFORE the OS permission
/// popup is triggered (`09-SPEC-TRANSVERSAL.md` section 3).
///
/// Returns `true` if the user taps Continue, or `false` if cancelled.
Future<bool> showPermissionRationaleDialog(
  BuildContext context,
  AppPermissionType permission,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) =>
        _PermissionRationaleDialog(permission: permission),
  );
  return result ?? false;
}

/// Displays a graceful-degradation explanation dialog when an OS permission was
/// denied or permanently blocked, offering a direct link to system settings
/// and an optional fallback action (e.g. manual city picker for location).
Future<void> showPermissionDeniedDialog(
  BuildContext context, {
  required AppPermissionType permission,
  required Future<bool> Function() onOpenSettings,
  VoidCallback? onFallbackAction,
  String? fallbackActionLabel,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _PermissionDeniedDialog(
      permission: permission,
      onOpenSettings: onOpenSettings,
      onFallbackAction: onFallbackAction,
      fallbackActionLabel: fallbackActionLabel,
    ),
  );
}

/// Localized copy helper for [AppPermissionType].
abstract final class PermissionCopy {
  static String title(AppLocalizations l10n, AppPermissionType permission) {
    return switch (permission) {
      AppPermissionType.calendar => l10n.permissionCalendarTitle,
      AppPermissionType.notifications => l10n.permissionNotificationsTitle,
      AppPermissionType.location => l10n.permissionLocationTitle,
      AppPermissionType.contacts => l10n.permissionContactsTitle,
      AppPermissionType.photos ||
      AppPermissionType.camera => l10n.permissionPhotosTitle,
    };
  }

  static String rationale(AppLocalizations l10n, AppPermissionType permission) {
    return switch (permission) {
      AppPermissionType.calendar => l10n.permissionCalendarRationale,
      AppPermissionType.notifications => l10n.permissionNotificationsRationale,
      AppPermissionType.location => l10n.permissionLocationRationale,
      AppPermissionType.contacts => l10n.permissionContactsRationale,
      AppPermissionType.photos ||
      AppPermissionType.camera => l10n.permissionPhotosRationale,
    };
  }

  static String deniedFallback(
    AppLocalizations l10n,
    AppPermissionType permission,
  ) {
    return switch (permission) {
      AppPermissionType.calendar => l10n.permissionCalendarDeniedFallback,
      AppPermissionType.notifications =>
        l10n.permissionNotificationsDeniedFallback,
      AppPermissionType.location => l10n.permissionLocationDeniedFallback,
      AppPermissionType.contacts => l10n.permissionContactsDeniedFallback,
      AppPermissionType.photos ||
      AppPermissionType.camera => l10n.permissionPhotosDeniedFallback,
    };
  }

  static IconData icon(AppPermissionType permission) {
    return switch (permission) {
      AppPermissionType.calendar => Icons.calendar_month_rounded,
      AppPermissionType.notifications => Icons.notifications_active_outlined,
      AppPermissionType.location => Icons.location_on_outlined,
      AppPermissionType.contacts => Icons.contacts_outlined,
      AppPermissionType.photos => Icons.photo_library_outlined,
      AppPermissionType.camera => Icons.photo_camera_outlined,
    };
  }
}

class _PermissionRationaleDialog extends StatelessWidget {
  const _PermissionRationaleDialog({required this.permission});

  final AppPermissionType permission;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    return AlertDialog(
      key: ValueKey<String>('permission_rationale_dialog_${permission.name}'),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      icon: Icon(
        PermissionCopy.icon(permission),
        size: 32,
        color: colors.brandPrimary,
      ),
      title: Text(
        PermissionCopy.title(l10n, permission),
        style: AppTypography.cardTitle(colors),
        textAlign: TextAlign.center,
      ),
      content: Text(
        PermissionCopy.rationale(l10n, permission),
        style: AppTypography.body(colors).copyWith(color: colors.textSecondary),
        textAlign: TextAlign.center,
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('permission_rationale_cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('permission_rationale_continue'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.brandPrimary,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.permissionContinue),
        ),
      ],
    );
  }
}

class _PermissionDeniedDialog extends StatelessWidget {
  const _PermissionDeniedDialog({
    required this.permission,
    required this.onOpenSettings,
    this.onFallbackAction,
    this.fallbackActionLabel,
  });

  final AppPermissionType permission;
  final Future<bool> Function() onOpenSettings;
  final VoidCallback? onFallbackAction;
  final String? fallbackActionLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    return AlertDialog(
      key: ValueKey<String>('permission_denied_dialog_${permission.name}'),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      icon: Icon(
        PermissionCopy.icon(permission),
        size: 32,
        color: colors.warning,
      ),
      title: Text(
        PermissionCopy.title(l10n, permission),
        style: AppTypography.cardTitle(colors),
        textAlign: TextAlign.center,
      ),
      content: Text(
        PermissionCopy.deniedFallback(l10n, permission),
        style: AppTypography.body(colors).copyWith(color: colors.textSecondary),
        textAlign: TextAlign.center,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionClose),
        ),
        if (onFallbackAction != null && fallbackActionLabel != null)
          TextButton(
            key: const ValueKey<String>('permission_denied_fallback_button'),
            onPressed: () {
              Navigator.of(context).pop();
              onFallbackAction!();
            },
            child: Text(fallbackActionLabel!),
          ),
        FilledButton(
          key: const ValueKey<String>('permission_denied_open_settings'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.brandPrimary,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            Navigator.of(context).pop();
            await onOpenSettings();
          },
          child: Text(l10n.permissionOpenSettings),
        ),
      ],
    );
  }
}
