// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/permissions/permission_dialogs.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/settings/presentation/widgets/settings_tiles.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';
import 'package:uuid/uuid.dart';

/// Accounts & calendars management sub-screen (`/settings/calendars`,
/// `09-SPEC-TRANSVERSAL.md` section 2.1).
class CalendarsSettingsScreen extends ConsumerStatefulWidget {
  const CalendarsSettingsScreen({super.key});

  @override
  ConsumerState<CalendarsSettingsScreen> createState() =>
      _CalendarsSettingsScreenState();
}

class _CalendarsSettingsScreenState
    extends ConsumerState<CalendarsSettingsScreen> {
  static const Uuid _uuid = Uuid();

  AppPermissionStatus _calendarPermissionStatus = AppPermissionStatus.denied;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshPermissionStatus());
  }

  Future<void> _refreshPermissionStatus() async {
    final status = await ref
        .read(permissionServiceProvider)
        .check(AppPermissionType.calendar);
    if (!mounted) {
      return;
    }
    setState(() => _calendarPermissionStatus = status);
  }

  Future<void> _handleSyncNow() async {
    if (_isSyncing) {
      return;
    }
    final permissionService = ref.read(permissionServiceProvider);
    final permResult = await permissionService.requestJustInTime(
      AppPermissionType.calendar,
      onRationale: (perm) => showPermissionRationaleDialog(context, perm),
    );
    if (!mounted) {
      return;
    }
    setState(() => _calendarPermissionStatus = permResult.status);

    if (!permResult.isGranted) {
      if (!permResult.rationaleCancelled) {
        await showPermissionDeniedDialog(
          context,
          permission: AppPermissionType.calendar,
          onOpenSettings: permissionService.openSystemSettings,
        );
      }
      return;
    }

    setState(() => _isSyncing = true);
    try {
      final result = await ref
          .read(calendarControllerProvider.notifier)
          .syncNativeCalendars();
      if (!mounted) {
        return;
      }
      final l10n = context.l10n;
      final message = switch (result.status) {
        NativeSyncStatus.synced => l10n.calendarSyncCompleted,
        NativeSyncStatus.permissionDenied => l10n.calendarSyncPermissionDenied,
        NativeSyncStatus.error => l10n.calendarSyncFailed,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _openLocalCalendarEditor({CalendarAccount? existing}) async {
    final result = await showModalBottomSheet<_LocalCalendarDraft>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _LocalCalendarEditorSheet(existing: existing),
    );
    if (result == null) {
      return;
    }

    final repo = ref.read(calendarRepositoryProvider);
    final allCalendars = await repo.getCalendars();

    if (result.deleteRequested && existing != null) {
      await repo.deleteLocalCalendar(existing.id);
      return;
    }

    if (result.isDefault) {
      for (final cal in allCalendars) {
        if (cal.isDefault && cal.id != existing?.id) {
          await repo.upsertLocalCalendar(cal.copyWith(isDefault: false));
        }
      }
    }

    final now = ref.read(clockProvider).now().toUtc();
    final updated = CalendarAccount(
      id: existing?.id ?? 'local-${_uuid.v4()}',
      name: result.name.trim(),
      colorHex: result.colorHex,
      sourceType: CalendarSourceType.local,
      isVisible: existing?.isVisible ?? true,
      isDefault: result.isDefault,
      isReadOnly: false,
      createdAt: existing?.createdAt ?? now,
    );
    await repo.upsertLocalCalendar(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final calendars =
        ref.watch(calendarAccountsProvider).asData?.value ??
        const <CalendarAccount>[];
    final nativeCalendars = calendars.where((c) => c.isNative).toList();
    final localCalendars = calendars.where((c) => !c.isNative).toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          l10n.settingsAccountsCalendars,
          style: AppTypography.pageTitle(colors),
        ),
        actions: <Widget>[
          IconButton(
            key: const ValueKey<String>('settings_calendars_sync_button'),
            tooltip: l10n.calendarSyncNow,
            onPressed: _isSyncing ? null : () => unawaited(_handleSyncNow()),
            icon: _isSyncing
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.brandPrimary,
                    ),
                  )
                : Icon(Icons.sync_rounded, color: colors.brandPrimary),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          32,
        ),
        children: <Widget>[
          SettingsSectionHeader(title: l10n.settingsNativeCalendarsSection),
          OkGroupedCard(
            children: <Widget>[
              if (!_calendarPermissionStatus.isGranted)
                _NativePermissionBanner(
                  status: _calendarPermissionStatus,
                  onAuthorize: () => unawaited(_handleSyncNow()),
                  onOpenSettings: () => unawaited(
                    ref.read(permissionServiceProvider).openSystemSettings(),
                  ),
                ),
              if (nativeCalendars.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.settingsNoNativeCalendars,
                    style: AppTypography.body(colors)
                        .copyWith(color: colors.textSecondary),
                  ),
                )
              else
                for (final cal in nativeCalendars)
                  _CalendarAccountRow(
                    calendar: cal,
                    subtitle: cal.accountName?.isNotEmpty == true
                        ? '${cal.accountName} · ${cal.isReadOnly ? l10n.eventCalendarReadOnly : l10n.settingsCalendarNativeSynced}'
                        : (cal.isReadOnly
                              ? l10n.eventCalendarReadOnly
                              : l10n.settingsCalendarNativeSynced),
                    onToggleVisible: (visible) {
                      unawaited(
                        ref
                            .read(calendarControllerProvider.notifier)
                            .setCalendarVisibility(cal.id, isVisible: visible),
                      );
                    },
                  ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: OutlinedButton.icon(
                  key: const ValueKey<String>(
                    'settings_calendars_sync_cta_button',
                  ),
                  onPressed: _isSyncing
                      ? null
                      : () => unawaited(_handleSyncNow()),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    foregroundColor: colors.brandPrimary,
                    side: BorderSide(color: colors.brandPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: Text(l10n.calendarSyncNow),
                ),
              ),
            ],
          ),

          SettingsSectionHeader(title: l10n.settingsLocalCalendarsSection),
          OkGroupedCard(
            children: <Widget>[
              for (final cal in localCalendars)
                _CalendarAccountRow(
                  calendar: cal,
                  subtitle: cal.isDefault
                      ? l10n.settingsCalendarDefaultBadge
                      : null,
                  onTap: () =>
                      unawaited(_openLocalCalendarEditor(existing: cal)),
                  onToggleVisible: (visible) {
                    unawaited(
                      ref
                          .read(calendarControllerProvider.notifier)
                          .setCalendarVisibility(cal.id, isVisible: visible),
                    );
                  },
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  key: const ValueKey<String>(
                    'settings_add_local_calendar_button',
                  ),
                  onPressed: () => unawaited(_openLocalCalendarEditor()),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: colors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(l10n.settingsAddLocalCalendar),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NativePermissionBanner extends StatelessWidget {
  const _NativePermissionBanner({
    required this.status,
    required this.onAuthorize,
    required this.onOpenSettings,
  });

  final AppPermissionStatus status;
  final VoidCallback onAuthorize;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final openOs = status.requiresSettingsRedirect;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Container(
        key: const ValueKey<String>('settings_calendars_permission_banner'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.brandPrimaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.permissionCalendarDeniedFallback,
              style: AppTypography.body(colors).copyWith(fontSize: 13),
            ),
            const SizedBox(height: 6),
            TextButton(
              key: const ValueKey<String>(
                'settings_calendars_authorize_button',
              ),
              onPressed: openOs ? onOpenSettings : onAuthorize,
              style: TextButton.styleFrom(
                foregroundColor: colors.brandPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(48, 40),
              ),
              child: Text(
                openOs
                    ? l10n.permissionOpenSettings
                    : l10n.settingsAuthorizeCalendarAccess,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarAccountRow extends StatelessWidget {
  const _CalendarAccountRow({
    required this.calendar,
    this.subtitle,
    this.onTap,
    required this.onToggleVisible,
  });

  final CalendarAccount calendar;
  final String? subtitle;
  final VoidCallback? onTap;
  final ValueChanged<bool> onToggleVisible;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return InkWell(
      key: ValueKey<String>('settings_calendar_row_${calendar.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: Color(calendar.colorHex),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    calendar.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle(colors),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(colors),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              key: ValueKey<String>('settings_calendar_switch_${calendar.id}'),
              value: calendar.isVisible,
              onChanged: onToggleVisible,
              activeThumbColor: Colors.white,
              activeTrackColor: colors.brandPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

final class _LocalCalendarDraft {
  const _LocalCalendarDraft({
    required this.name,
    required this.colorHex,
    required this.isDefault,
    this.deleteRequested = false,
  });

  final String name;
  final int colorHex;
  final bool isDefault;
  final bool deleteRequested;
}

class _LocalCalendarEditorSheet extends StatefulWidget {
  const _LocalCalendarEditorSheet({this.existing});

  final CalendarAccount? existing;

  @override
  State<_LocalCalendarEditorSheet> createState() =>
      _LocalCalendarEditorSheetState();
}

class _LocalCalendarEditorSheetState extends State<_LocalCalendarEditorSheet> {
  late final TextEditingController _nameController;
  late int _colorHex;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _colorHex =
        widget.existing?.colorHex ?? AppColors.categoryPalette.first.toARGB32();
    _isDefault = widget.existing?.isDefault ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canDelete =
        widget.existing != null &&
        widget.existing!.id != DatabaseDefaults.defaultCalendarId;

    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset + 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: OkSheetHandle()),
              const SizedBox(height: 12),
              Text(
                widget.existing == null
                    ? l10n.settingsAddLocalCalendar
                    : l10n.settingsEditLocalCalendar,
                style: AppTypography.pageTitle(colors),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey<String>('settings_local_calendar_name'),
                controller: _nameController,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.settingsCalendarNameHint,
                  filled: true,
                  fillColor: colors.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (final swatch in AppColors.categoryPalette)
                    GestureDetector(
                      onTap: () =>
                          setState(() => _colorHex = swatch.toARGB32()),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: swatch,
                          shape: BoxShape.circle,
                          border: _colorHex == swatch.toARGB32()
                              ? Border.all(
                                  color: colors.textPrimary,
                                  width: 2.5,
                                )
                              : null,
                        ),
                        child: _colorHex == swatch.toARGB32()
                            ? const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                key: const ValueKey<String>(
                  'settings_local_calendar_default_switch',
                ),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.settingsCalendarSetDefault,
                  style: AppTypography.cardTitle(colors),
                ),
                value: _isDefault,
                activeThumbColor: Colors.white,
                activeTrackColor: colors.brandPrimary,
                onChanged: (value) => setState(() => _isDefault = value),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  if (canDelete) ...<Widget>[
                    OutlinedButton(
                      key: const ValueKey<String>(
                        'settings_local_calendar_delete_button',
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        foregroundColor: colors.danger,
                        side: BorderSide(color: colors.danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(
                          _LocalCalendarDraft(
                            name: _nameController.text,
                            colorHex: _colorHex,
                            isDefault: _isDefault,
                            deleteRequested: true,
                          ),
                        );
                      },
                      child: Text(l10n.actionDelete),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey<String>(
                        'settings_local_calendar_save_button',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      onPressed: _nameController.text.trim().isEmpty
                          ? null
                          : () {
                              Navigator.of(context).pop(
                                _LocalCalendarDraft(
                                  name: _nameController.text.trim(),
                                  colorHex: _colorHex,
                                  isDefault: _isDefault,
                                ),
                              );
                            },
                      child: Text(l10n.actionSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
