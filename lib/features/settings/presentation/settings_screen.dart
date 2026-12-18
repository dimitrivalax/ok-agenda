// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/permissions/permission_dialogs.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_grouped_card.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/widgets/event_form_pickers.dart';
import 'package:ok_agenda/features/settings/domain/all_day_reminder_schedule.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/eupl_license_text.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/settings/presentation/widgets/settings_tiles.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Complete Settings screen (`/settings`) covering all 7 sections of
/// `09-SPEC-TRANSVERSAL.md` section 2.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  AppPermissionStatus _notificationPermissionStatus =
      AppPermissionStatus.granted;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshNotificationPermissionStatus());
  }

  Future<void> _refreshNotificationPermissionStatus() async {
    final status = await ref
        .read(permissionServiceProvider)
        .check(AppPermissionType.notifications);
    if (!mounted) {
      return;
    }
    setState(() => _notificationPermissionStatus = status);
  }

  Future<void> _rescheduleNotifications(AppSettings updatedSettings) async {
    try {
      final db = ref.read(appDatabaseProvider);
      await ref
          .read(localNotificationServiceProvider)
          .rescheduleFromDatabase(
            calendarDao: db.calendarDao,
            taskDao: db.taskDao,
            noteDao: db.noteDao,
            notificationsEnabled: updatedSettings.notificationsEnabled,
            allDayReminderMinutes: updatedSettings.allDayReminderMinutes,
          );
    } catch (_) {
      // Ignore notification plugin unavailability on headless platforms.
    }
  }

  Future<void> _handleNotificationsToggle(bool enable) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    if (!enable) {
      await controller.setNotificationsEnabled(false);
      final updated = await ref.read(settingsRepositoryProvider).getSettings();
      await _rescheduleNotifications(updated);
      return;
    }

    final permissionService = ref.read(permissionServiceProvider);
    final result = await permissionService.requestJustInTime(
      AppPermissionType.notifications,
      onRationale: (perm) => showPermissionRationaleDialog(context, perm),
    );
    if (!mounted) {
      return;
    }
    setState(() => _notificationPermissionStatus = result.status);

    if (result.isGranted) {
      await controller.setNotificationsEnabled(true);
      final updated = await ref.read(settingsRepositoryProvider).getSettings();
      await _rescheduleNotifications(updated);
      return;
    }

    await controller.setNotificationsEnabled(false);
    if (!result.rationaleCancelled && mounted) {
      await showPermissionDeniedDialog(
        context,
        permission: AppPermissionType.notifications,
        onOpenSettings: permissionService.openSystemSettings,
      );
    }
  }

  Future<void> _handleContactsToggle(bool enable) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    if (!enable) {
      await controller.setContactsSyncEnabled(false);
      return;
    }

    final permissionService = ref.read(permissionServiceProvider);
    final result = await permissionService.requestJustInTime(
      AppPermissionType.contacts,
      onRationale: (perm) => showPermissionRationaleDialog(context, perm),
    );
    if (!mounted) {
      return;
    }

    if (result.isGranted) {
      await controller.setContactsSyncEnabled(true);
      return;
    }

    // Graceful degradation: keep switch OFF and explain manual email still works.
    await controller.setContactsSyncEnabled(false);
    if (!result.rationaleCancelled && mounted) {
      await showPermissionDeniedDialog(
        context,
        permission: AppPermissionType.contacts,
        onOpenSettings: permissionService.openSystemSettings,
      );
    }
  }

  Future<void> _handleTimezoneLockToggle(
    bool lock,
    AppSettings settings,
  ) async {
    final deviceTz =
        ref.read(deviceTimezoneIdProvider).asData?.value ?? 'Europe/Paris';
    final effectiveId = settings.lockedTimezoneId?.trim().isNotEmpty == true
        ? settings.lockedTimezoneId!
        : (deviceTz == 'UTC' ? 'Europe/Paris' : deviceTz);
    await ref
        .read(settingsControllerProvider.notifier)
        .setTimezoneLock(
          lockTimezone: lock,
          lockedTimezoneId: lock ? effectiveId : null,
        );
  }

  Future<void> _pickFirstDayOfWeek(AppSettings settings) async {
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SingleChoiceSheet<int>(
        title: l10n.settingsFirstDayOfWeek,
        selectedValue: settings.firstDayOfWeek,
        options: <({int value, String label, Key key})>[
          for (final weekday in kFirstDayOfWeekOptions)
            (
              value: weekday,
              label: _weekdayFullLabel(weekday, l10n),
              key: ValueKey<String>('settings_first_day_option_$weekday'),
            ),
        ],
      ),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setFirstDayOfWeek(selected);
    }
  }

  Future<void> _pickWeekendDays(AppSettings settings) async {
    final selected = await showModalBottomSheet<List<int>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _WeekendPickerSheet(initialDays: settings.weekendDays),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setWeekendDays(selected);
    }
  }

  Future<void> _pickLockedTimezone(AppSettings settings) async {
    final current =
        settings.lockedTimezoneId ??
        ref.read(deviceTimezoneIdProvider).asData?.value ??
        'Europe/Paris';
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TimezonePickerSheet(selectedTimezoneId: current),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setTimezoneLock(lockTimezone: true, lockedTimezoneId: selected);
    }
  }

  Future<void> _pickDefaultReminder(AppSettings settings) async {
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _SingleChoiceSheet<int>(
        title: l10n.settingsDefaultReminder,
        selectedValue: settings.defaultReminderMinutes,
        options: <({int value, String label, Key key})>[
          for (final minutes in kDefaultReminderSettingOptions)
            (
              value: minutes,
              label: minutes < 0
                  ? l10n.settingsReminderNone
                  : formatReminderOffset(minutes, l10n),
              key: ValueKey<String>('settings_default_reminder_opt_$minutes'),
            ),
        ],
      ),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setDefaultReminderMinutes(selected);
    }
  }

  Future<void> _pickAllDayReminder(AppSettings settings) async {
    final current = AllDayReminderSchedule.fromStorageMinutes(
      settings.allDayReminderMinutes,
    );
    final selected = await showModalBottomSheet<AllDayReminderSchedule>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AllDayReminderPickerSheet(initialSchedule: current),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setAllDayReminderMinutes(selected.toStorageMinutes());
      final updated = await ref.read(settingsRepositoryProvider).getSettings();
      await _rescheduleNotifications(updated);
    }
  }

  Future<void> _pickThemeMode(AppSettings settings) async {
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<AppThemeMode>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SingleChoiceSheet<AppThemeMode>(
        title: l10n.settingsThemeTitle,
        selectedValue: settings.themeMode,
        options: <({AppThemeMode value, String label, Key key})>[
          (
            value: AppThemeMode.system,
            label: l10n.settingsThemeSystem,
            key: const ValueKey<String>('settings_theme_option_system'),
          ),
          (
            value: AppThemeMode.light,
            label: l10n.settingsThemeLight,
            key: const ValueKey<String>('settings_theme_option_light'),
          ),
          (
            value: AppThemeMode.dark,
            label: l10n.settingsThemeDark,
            key: const ValueKey<String>('settings_theme_option_dark'),
          ),
        ],
      ),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setThemeMode(selected);
    }
  }

  Future<void> _pickLocale(AppSettings settings) async {
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<AppLocaleCode>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SingleChoiceSheet<AppLocaleCode>(
        title: l10n.settingsLanguageTitle,
        selectedValue: settings.localeCode,
        options: <({AppLocaleCode value, String label, Key key})>[
          (
            value: AppLocaleCode.fr,
            label: l10n.settingsLanguageFrench,
            key: const ValueKey<String>('settings_locale_option_fr'),
          ),
          (
            value: AppLocaleCode.en,
            label: l10n.settingsLanguageEnglish,
            key: const ValueKey<String>('settings_locale_option_en'),
          ),
        ],
      ),
    );
    if (selected != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setLocaleCode(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final settings =
        ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
    final calendarsCount =
        ref.watch(calendarAccountsProvider).asData?.value.length ?? 0;
    final deviceTz =
        ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'Europe/Paris';
    final notificationsBlocked =
        _notificationPermissionStatus.requiresSettingsRedirect;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(l10n.settingsTitle, style: AppTypography.pageTitle(colors)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          32,
        ),
        children: <Widget>[
          // Section 1 — Agendas & Jours fériés
          SettingsSectionHeader(title: l10n.settingsSectionCalendarsHolidays),
          OkGroupedCard(
            children: <Widget>[
              SettingsValueTile(
                key: const ValueKey<String>('settings_calendars_tile'),
                title: l10n.settingsAccountsCalendars,
                trailingValue: calendarsCount > 0
                    ? l10n.settingsCalendarsCount(calendarsCount)
                    : null,
                onTap: () => unawaited(context.push('/settings/calendars')),
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_holidays_tile'),
                title: l10n.settingsHolidaysTitle,
                trailingValue: _formatHolidaysSummary(settings, l10n),
                onTap: () => unawaited(context.push('/settings/holidays')),
              ),
            ],
          ),

          // Section 2 — PARAMÈTRES D'AFFICHAGE DE L'AGENDA
          SettingsSectionHeader(title: l10n.settingsSectionCalendarDisplay),
          OkGroupedCard(
            children: <Widget>[
              SettingsSwitchTile(
                title: l10n.settingsShowWeekNumbers,
                subtitle: l10n.settingsShowWeekNumbersSubtitle,
                switchKey: const ValueKey<String>(
                  'settings_week_numbers_switch',
                ),
                value: settings.showWeekNumbers,
                onChanged: (value) {
                  unawaited(
                    ref
                        .read(settingsControllerProvider.notifier)
                        .setShowWeekNumbers(value),
                  );
                },
              ),
              SettingsSwitchTile(
                title: l10n.settingsShowImportantDates,
                switchKey: const ValueKey<String>(
                  'settings_important_dates_switch',
                ),
                value: settings.showImportantDatesInMonth,
                onChanged: (value) {
                  unawaited(
                    ref
                        .read(settingsControllerProvider.notifier)
                        .setShowImportantDatesInMonth(value),
                  );
                },
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_first_day_tile'),
                title: l10n.settingsFirstDayOfWeek,
                trailingValue: _weekdayFullLabel(settings.firstDayOfWeek, l10n),
                onTap: () => unawaited(_pickFirstDayOfWeek(settings)),
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_weekend_tile'),
                title: l10n.settingsCustomWeekend,
                trailingValue: _formatWeekendSummary(
                  settings.weekendDays,
                  l10n,
                ),
                onTap: () => unawaited(_pickWeekendDays(settings)),
              ),
            ],
          ),

          // Section 3 — Fuseau horaire
          SettingsSectionHeader(title: l10n.settingsSectionTimezone),
          OkGroupedCard(
            children: <Widget>[
              SettingsSwitchTile(
                title: l10n.settingsLockTimezone,
                subtitle: l10n.settingsLockTimezoneSubtitle,
                switchKey: const ValueKey<String>(
                  'settings_lock_timezone_switch',
                ),
                value: settings.lockTimezone,
                onChanged: (value) =>
                    unawaited(_handleTimezoneLockToggle(value, settings)),
              ),
              if (settings.lockTimezone)
                SettingsValueTile(
                  key: const ValueKey<String>('settings_locked_timezone_tile'),
                  title: l10n.settingsLockedTimezoneLabel,
                  trailingValue: settings.lockedTimezoneId ?? deviceTz,
                  onTap: () => unawaited(_pickLockedTimezone(settings)),
                ),
            ],
          ),

          // Section 4 — PARAMÈTRES DE RAPPEL
          SettingsSectionHeader(title: l10n.settingsSectionReminders),
          OkGroupedCard(
            children: <Widget>[
              SettingsSwitchTile(
                title: l10n.settingsNotificationsTitle,
                switchKey: const ValueKey<String>(
                  'settings_notifications_switch',
                ),
                value: settings.notificationsEnabled && !notificationsBlocked,
                onChanged: (value) =>
                    unawaited(_handleNotificationsToggle(value)),
              ),
              if (notificationsBlocked)
                _NotificationBlockedBanner(
                  onOpenSettings: () => unawaited(
                    ref.read(permissionServiceProvider).openSystemSettings(),
                  ),
                ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_default_reminder_tile'),
                title: l10n.settingsDefaultReminder,
                trailingValue: settings.defaultReminderMinutes < 0
                    ? l10n.settingsReminderNone
                    : formatReminderOffset(
                        settings.defaultReminderMinutes,
                        l10n,
                      ),
                onTap: () => unawaited(_pickDefaultReminder(settings)),
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_all_day_reminder_tile'),
                title: l10n.settingsAllDayReminder,
                trailingValue: _formatAllDaySummary(
                  settings.allDayReminderMinutes,
                  l10n,
                ),
                onTap: () => unawaited(_pickAllDayReminder(settings)),
              ),
            ],
          ),

          // Section 5 — Contacts & Météo
          SettingsSectionHeader(title: l10n.settingsSectionContactsWeather),
          OkGroupedCard(
            children: <Widget>[
              SettingsSwitchTile(
                title: l10n.settingsContactsData,
                subtitle: l10n.settingsContactsDataSubtitle,
                switchKey: const ValueKey<String>('settings_contacts_switch'),
                value: settings.contactsSyncEnabled,
                onChanged: (value) => unawaited(_handleContactsToggle(value)),
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_weather_tile'),
                title: l10n.settingsWeatherTitle,
                trailingValue: _formatWeatherSummary(settings, l10n),
                onTap: () => unawaited(context.push('/settings/weather')),
              ),
            ],
          ),

          // Section 6 — APPARENCE & LANGUE
          SettingsSectionHeader(title: l10n.settingsSectionAppearanceLanguage),
          OkGroupedCard(
            children: <Widget>[
              SettingsValueTile(
                key: const ValueKey<String>('settings_theme_tile'),
                title: l10n.settingsThemeTitle,
                trailingValue: _formatThemeMode(settings.themeMode, l10n),
                onTap: () => unawaited(_pickThemeMode(settings)),
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_locale_tile'),
                title: l10n.settingsLanguageTitle,
                trailingValue: settings.localeCode == AppLocaleCode.en
                    ? l10n.settingsLanguageEnglish
                    : l10n.settingsLanguageFrench,
                onTap: () => unawaited(_pickLocale(settings)),
              ),
            ],
          ),

          // Section 7 — À propos & Licence Open Source
          SettingsSectionHeader(title: l10n.settingsSectionAbout),
          OkGroupedCard(
            children: <Widget>[
              SettingsValueTile(
                key: const ValueKey<String>('settings_version_tile'),
                title: l10n.settingsAboutVersion,
                trailingValue: l10n.settingsAboutVersionValue,
                showChevron: false,
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_license_eupl_tile'),
                title: l10n.settingsAboutLicenseTitle,
                subtitle: l10n.settingsAboutLicenseSubtitle,
                trailingValue: l10n.settingsAboutLicenseValue,
                onTap: () {
                  unawaited(
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EuplLicenseScreen(),
                      ),
                    ),
                  );
                },
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_source_repo_tile'),
                title: l10n.settingsAboutSourceRepoTitle,
                subtitle: kOkAgendaRepositoryUrl,
                onTap: () {
                  Clipboard.setData(
                    const ClipboardData(text: kOkAgendaRepositoryUrl),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.settingsAboutSourceRepoCopied)),
                  );
                },
              ),
              SettingsValueTile(
                key: const ValueKey<String>('settings_open_meteo_tile'),
                title: l10n.settingsAboutOpenMeteoTitle,
                subtitle: l10n.settingsAboutOpenMeteoSubtitle,
                showChevron: false,
              ),
              SettingsValueTile(
                key: const ValueKey<String>(
                  'settings_third_party_licenses_tile',
                ),
                title: l10n.settingsAboutThirdPartyLicenses,
                subtitle: l10n.settingsAboutThirdPartySubtitle,
                onTap: () {
                  showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                    applicationVersion: '1.0.0',
                    applicationLegalese: l10n.settingsAboutLicenseValue,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotificationBlockedBanner extends StatelessWidget {
  const _NotificationBlockedBanner({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Container(
        key: const ValueKey<String>('settings_notifications_blocked_banner'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.brandPrimaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.settingsNotificationsBlockedBanner,
              style: AppTypography.body(colors).copyWith(fontSize: 13),
            ),
            const SizedBox(height: 6),
            TextButton(
              key: const ValueKey<String>(
                'settings_notifications_open_os_button',
              ),
              onPressed: onOpenSettings,
              style: TextButton.styleFrom(
                foregroundColor: colors.brandPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(48, 40),
              ),
              child: Text(l10n.permissionOpenSettings),
            ),
          ],
        ),
      ),
    );
  }
}

class _SingleChoiceSheet<T> extends StatelessWidget {
  const _SingleChoiceSheet({
    required this.title,
    required this.selectedValue,
    required this.options,
  });

  final String title;
  final T selectedValue;
  final List<({T value, String label, Key key})> options;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 8),
            const Center(child: OkSheetHandle()),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(title, style: AppTypography.pageTitle(colors)),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: colors.divider,
                ),
                itemBuilder: (context, index) {
                  final option = options[index];
                  final isSelected = option.value == selectedValue;
                  return ListTile(
                    key: option.key,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(
                      option.label,
                      style: AppTypography.cardTitle(colors).copyWith(
                        color: isSelected
                            ? colors.brandPrimary
                            : colors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                        : null,
                    onTap: () => Navigator.of(context).pop(option.value),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _WeekendPickerSheet extends StatefulWidget {
  const _WeekendPickerSheet({required this.initialDays});

  final List<int> initialDays;

  @override
  State<_WeekendPickerSheet> createState() => _WeekendPickerSheetState();
}

class _WeekendPickerSheetState extends State<_WeekendPickerSheet> {
  late Set<int> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDays.toSet();
  }

  void _toggleDay(int isoWeekday) {
    setState(() {
      if (_selected.contains(isoWeekday)) {
        _selected.remove(isoWeekday);
      } else if (_selected.length < 3) {
        _selected.add(isoWeekday);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final ordered = _selected.toList()..sort();

    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: OkSheetHandle()),
              const SizedBox(height: 12),
              Text(
                l10n.settingsCustomWeekend,
                style: AppTypography.pageTitle(colors),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.settingsWeekendHelper,
                style: AppTypography.body(colors)
                    .copyWith(color: colors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              for (var day = 1; day <= 7; day++)
                CheckboxListTile(
                  key: ValueKey<String>('settings_weekend_day_$day'),
                  value: _selected.contains(day),
                  activeColor: colors.brandPrimary,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _weekdayFullLabel(day, l10n),
                    style: AppTypography.cardTitle(colors),
                  ),
                  onChanged: (!_selected.contains(day) && _selected.length >= 3)
                      ? null
                      : (_) => _toggleDay(day),
                ),
              const SizedBox(height: 12),
              FilledButton(
                key: const ValueKey<String>('settings_weekend_save_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.brandPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(ordered),
                child: Text(l10n.actionSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimezonePickerSheet extends ConsumerStatefulWidget {
  const _TimezonePickerSheet({required this.selectedTimezoneId});

  final String selectedTimezoneId;

  @override
  ConsumerState<_TimezonePickerSheet> createState() =>
      _TimezonePickerSheetState();
}

class _TimezonePickerSheetState extends ConsumerState<_TimezonePickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final timezoneService = ref.watch(timezoneServiceProvider);
    final nowUtc = ref.watch(clockProvider).now().toUtc();
    final allZones = timezoneService.availableTimezones();
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? allZones
        : allZones
              .where((tzId) => tzId.toLowerCase().contains(normalized))
              .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 8),
              const OkSheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: TextField(
                  key: const ValueKey<String>('settings_timezone_search_input'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.eventTimezoneSearchHint,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colors.textSecondary,
                    ),
                    filled: true,
                    fillColor: colors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: colors.divider,
                  ),
                  itemBuilder: (context, index) {
                    final tzId = filtered[index];
                    final isSelected = tzId == widget.selectedTimezoneId;
                    return ListTile(
                      title: Text(
                        formatTimezoneLabel(tzId, timezoneService, nowUtc),
                        style: AppTypography.body(colors).copyWith(
                          color: isSelected
                              ? colors.brandPrimary
                              : colors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_rounded,
                              color: colors.brandPrimary,
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(tzId),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AllDayReminderPickerSheet extends StatefulWidget {
  const _AllDayReminderPickerSheet({required this.initialSchedule});

  final AllDayReminderSchedule initialSchedule;

  @override
  State<_AllDayReminderPickerSheet> createState() =>
      _AllDayReminderPickerSheetState();
}

class _AllDayReminderPickerSheetState
    extends State<_AllDayReminderPickerSheet> {
  late AllDayReminderSchedule _schedule;

  @override
  void initState() {
    super.initState();
    _schedule = widget.initialSchedule;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _schedule.hour, minute: _schedule.minute),
    );
    if (picked != null && mounted) {
      setState(() {
        _schedule = _schedule.copyWith(
          hour: picked.hour,
          minute: picked.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final dayOptions = <({int daysBefore, String label})>[
      (daysBefore: 0, label: l10n.settingsAllDaySameDay),
      (daysBefore: 1, label: l10n.settingsAllDayOneDayBefore),
      (daysBefore: 2, label: l10n.settingsAllDayTwoDaysBefore),
    ];

    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: OkSheetHandle()),
              const SizedBox(height: 12),
              Text(
                l10n.settingsAllDayReminder,
                style: AppTypography.pageTitle(colors),
              ),
              const SizedBox(height: 8),
              for (final option in dayOptions)
                ListTile(
                  key: ValueKey<String>(
                    'settings_all_day_days_${option.daysBefore}',
                  ),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    option.label,
                    style: AppTypography.cardTitle(colors),
                  ),
                  trailing: _schedule.daysBefore == option.daysBefore
                      ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                      : null,
                  onTap: () {
                    setState(() {
                      _schedule = _schedule.copyWith(
                        daysBefore: option.daysBefore,
                      );
                    });
                  },
                ),
              Divider(height: 1, color: colors.divider),
              ListTile(
                key: const ValueKey<String>('settings_all_day_time_tile'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.settingsAllDayReminderTimeLabel,
                  style: AppTypography.cardTitle(colors),
                ),
                trailing: Text(
                  _schedule.formatTime24h(),
                  style: AppTypography.cardTitle(colors)
                      .copyWith(color: colors.brandPrimary),
                ),
                onTap: () => unawaited(_pickTime()),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const ValueKey<String>('settings_all_day_save_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.brandPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(_schedule),
                child: Text(l10n.actionSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _weekdayFullLabel(int isoWeekday, AppLocalizations l10n) {
  return switch (isoWeekday) {
    1 => l10n.weekdayMonday,
    2 => l10n.weekdayTuesday,
    3 => l10n.weekdayWednesday,
    4 => l10n.weekdayThursday,
    5 => l10n.weekdayFriday,
    6 => l10n.weekdaySaturday,
    7 => l10n.weekdaySunday,
    _ => l10n.weekdayMonday,
  };
}

String _formatWeekendSummary(List<int> days, AppLocalizations l10n) {
  if (days.isEmpty) {
    return l10n.settingsWeekendNone;
  }
  final sorted = List<int>.of(days)..sort();
  return sorted.map((d) => _weekdayFullLabel(d, l10n)).join(', ');
}

String _formatHolidaysSummary(AppSettings settings, AppLocalizations l10n) {
  if (!settings.holidaysEnabled) {
    return l10n.settingsHolidaysDisabled;
  }
  final parsed = HolidayService.parseCountryAndRegion(
    settings.holidayCountryCode,
  );
  if (parsed.regionCode == FranceHolidayCalculator.alsaceMoselleRegionCode) {
    return l10n.settingsHolidaysFranceAlsace;
  }
  if (parsed.countryCode == FranceHolidayCalculator.frCountryCode) {
    return l10n.settingsHolidaysFrance;
  }
  return settings.holidayCountryCode;
}

String _formatAllDaySummary(int allDayReminderMinutes, AppLocalizations l10n) {
  final schedule = AllDayReminderSchedule.fromStorageMinutes(
    allDayReminderMinutes,
  );
  final dayLabel = switch (schedule.daysBefore) {
    0 => l10n.settingsAllDaySameDay,
    1 => l10n.settingsAllDayOneDayBefore,
    _ => l10n.settingsAllDayTwoDaysBefore,
  };
  return l10n.settingsAllDayReminderSummary(dayLabel, schedule.formatTime24h());
}

String _formatWeatherSummary(AppSettings settings, AppLocalizations l10n) {
  final unitLabel = settings.weatherUnit == WeatherUnit.fahrenheit
      ? '°F'
      : '°C';
  if (settings.weatherUseGps) {
    return l10n.settingsWeatherSummaryGps(unitLabel);
  }
  final city = settings.weatherManualCity?.trim();
  if (city != null && city.isNotEmpty) {
    return l10n.settingsWeatherSummaryCity(city, unitLabel);
  }
  return l10n.settingsWeatherManualUnset;
}

String _formatThemeMode(AppThemeMode mode, AppLocalizations l10n) {
  return switch (mode) {
    AppThemeMode.system => l10n.settingsThemeSystem,
    AppThemeMode.light => l10n.settingsThemeLight,
    AppThemeMode.dark => l10n.settingsThemeDark,
  };
}
