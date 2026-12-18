// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/settings/data/settings_repository_impl.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/domain/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_providers.g.dart';

/// Provides the persistent [SettingsRepository] backed by Drift.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return SettingsRepositoryImpl(db.settingsDao);
}

/// Reactive stream of [AppSettings] driven directly by SQLite changes.
@Riverpod(keepAlive: true)
Stream<AppSettings> appSettings(Ref ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.watchSettings();
}

/// Reactive Material [ThemeMode] derived from persisted [AppSettings].
@Riverpod(keepAlive: true)
ThemeMode appThemeMode(Ref ref) {
  final mode = ref.watch(
    appSettingsProvider.select(
      (asyncSettings) => asyncSettings.asData?.value.themeMode,
    ),
  );
  return switch (mode) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    AppThemeMode.system || null => ThemeMode.system,
  };
}

/// Reactive Flutter [Locale] derived from persisted [AppSettings].
@Riverpod(keepAlive: true)
Locale appLocale(Ref ref) {
  final localeCode = ref.watch(
    appSettingsProvider.select(
      (asyncSettings) => asyncSettings.asData?.value.localeCode,
    ),
  );
  return switch (localeCode) {
    AppLocaleCode.en => const Locale('en'),
    AppLocaleCode.fr || null => const Locale('fr'),
  };
}

/// Controller exposing mutation operations on [SettingsRepository].
@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  @override
  void build() {}

  SettingsRepository get _repository => ref.read(settingsRepositoryProvider);

  Future<void> setThemeMode(AppThemeMode themeMode) {
    return _repository.updateSettings(
      (current) => current.copyWith(themeMode: themeMode),
    );
  }

  Future<void> setLocaleCode(AppLocaleCode localeCode) {
    return _repository.updateSettings(
      (current) => current.copyWith(localeCode: localeCode),
    );
  }

  Future<void> setFirstDayOfWeek(int firstDayOfWeek) {
    return _repository.updateSettings(
      (current) => current.copyWith(firstDayOfWeek: firstDayOfWeek),
    );
  }

  Future<void> setWeekendDays(List<int> weekendDays) {
    return _repository.updateSettings(
      (current) => current.copyWith(weekendDays: weekendDays),
    );
  }

  Future<void> setShowWeekNumbers(bool showWeekNumbers) {
    return _repository.updateSettings(
      (current) => current.copyWith(showWeekNumbers: showWeekNumbers),
    );
  }

  Future<void> setShowImportantDatesInMonth(bool showImportantDatesInMonth) {
    return _repository.updateSettings(
      (current) => current.copyWith(
        showImportantDatesInMonth: showImportantDatesInMonth,
      ),
    );
  }

  Future<void> setTimezoneLock({
    required bool lockTimezone,
    String? lockedTimezoneId,
  }) {
    return _repository.updateSettings(
      (current) => current.copyWith(
        lockTimezone: lockTimezone,
        lockedTimezoneId: lockTimezone ? lockedTimezoneId : null,
      ),
    );
  }

  Future<void> setDefaultReminderMinutes(int minutes) {
    return _repository.updateSettings(
      (current) => current.copyWith(defaultReminderMinutes: minutes),
    );
  }

  Future<void> setAllDayReminderMinutes(int minutes) {
    return _repository.updateSettings(
      (current) => current.copyWith(allDayReminderMinutes: minutes),
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) {
    return _repository.updateSettings(
      (current) => current.copyWith(notificationsEnabled: enabled),
    );
  }

  Future<void> setContactsSyncEnabled(bool enabled) {
    return _repository.updateSettings(
      (current) => current.copyWith(contactsSyncEnabled: enabled),
    );
  }

  Future<void> setHolidayCountryCode(String countryCode) {
    return _repository.updateSettings(
      (current) => current.copyWith(holidayCountryCode: countryCode),
    );
  }

  Future<void> setHolidaysEnabled(bool enabled) {
    return _repository.updateSettings(
      (current) => current.copyWith(holidaysEnabled: enabled),
    );
  }

  Future<void> setShowIgnoredEvents(bool show) {
    return _repository.updateSettings(
      (current) => current.copyWith(showIgnoredEvents: show),
    );
  }

  Future<void> setShowTasksInCalendar(bool show) {
    return _repository.updateSettings(
      (current) => current.copyWith(showTasksInCalendar: show),
    );
  }

  Future<void> setShowNotesInCalendar(bool show) {
    return _repository.updateSettings(
      (current) => current.copyWith(showNotesInCalendar: show),
    );
  }

  Future<void> setWeatherUseGps(bool useGps) {
    return _repository.updateSettings(
      (current) => current.copyWith(weatherUseGps: useGps),
    );
  }

  Future<void> setWeatherManualLocation({
    required String city,
    required double lat,
    required double lon,
  }) {
    return _repository.updateSettings(
      (current) => current.copyWith(
        weatherUseGps: false,
        weatherManualCity: city,
        weatherManualLat: lat,
        weatherManualLon: lon,
      ),
    );
  }

  Future<void> setWeatherUnit(WeatherUnit unit) {
    return _repository.updateSettings(
      (current) => current.copyWith(weatherUnit: unit),
    );
  }

  Future<void> resetToDefaults() => _repository.resetToDefaults();
}
