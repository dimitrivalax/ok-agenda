// SPDX-License-Identifier: EUPL-1.2

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

/// Application theme preference independent of Flutter UI types.
enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.storageValue);

  final String storageValue;

  static AppThemeMode fromStorage(String? value) {
    return switch (value) {
      'light' => AppThemeMode.light,
      'dark' => AppThemeMode.dark,
      _ => AppThemeMode.system,
    };
  }
}

/// Supported UI locales (`03-DESIGN-SYSTEM.md`, `04-MODELE-DONNEES.md`).
enum AppLocaleCode {
  fr('fr'),
  en('en');

  const AppLocaleCode(this.storageValue);

  final String storageValue;

  static AppLocaleCode fromStorage(String? value) {
    return switch (value) {
      'en' => AppLocaleCode.en,
      _ => AppLocaleCode.fr,
    };
  }
}

/// Temperature display unit for the My Day weather card.
enum WeatherUnit {
  celsius('celsius'),
  fahrenheit('fahrenheit');

  const WeatherUnit(this.storageValue);

  final String storageValue;

  static WeatherUnit fromStorage(String? value) {
    return switch (value) {
      'fahrenheit' => WeatherUnit.fahrenheit,
      _ => WeatherUnit.celsius,
    };
  }
}

/// Persistent user preferences mirroring the `app_settings` table.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default(AppLocaleCode.fr) AppLocaleCode localeCode,
    @Default(1) int firstDayOfWeek,
    @Default(<int>[6, 7]) List<int> weekendDays,
    @Default(false) bool showWeekNumbers,
    @Default(true) bool showImportantDatesInMonth,
    @Default(false) bool lockTimezone,
    String? lockedTimezoneId,
    @Default(10) int defaultReminderMinutes,
    @Default(540) int allDayReminderMinutes,
    @Default(true) bool notificationsEnabled,
    @Default(false) bool contactsSyncEnabled,
    @Default('FR') String holidayCountryCode,
    @Default(true) bool holidaysEnabled,
    @Default(true) bool showIgnoredEvents,
    @Default(true) bool showTasksInCalendar,
    @Default(true) bool showNotesInCalendar,
    @Default(true) bool weatherUseGps,
    String? weatherManualCity,
    double? weatherManualLat,
    double? weatherManualLon,
    @Default(WeatherUnit.celsius) WeatherUnit weatherUnit,
  }) = _AppSettings;
}
