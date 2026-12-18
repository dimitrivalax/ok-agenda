// SPDX-License-Identifier: EUPL-1.2

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/daos/settings_dao.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/domain/settings_repository.dart';

/// Drift-backed implementation of [SettingsRepository].
final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._dao);

  final SettingsDao _dao;

  static const List<int> _defaultWeekendDays = <int>[6, 7];

  @override
  Stream<AppSettings> watchSettings() {
    return _dao.watchSettings().map(_fromRow);
  }

  @override
  Future<AppSettings> getSettings() async {
    final row = await _dao.getSettings();
    return _fromRow(row);
  }

  @override
  Future<void> saveSettings(AppSettings settings) {
    return _dao.upsertSettings(_toCompanion(settings));
  }

  @override
  Future<void> updateSettings(
    AppSettings Function(AppSettings current) transform,
  ) async {
    final current = await getSettings();
    final updated = transform(current);
    await saveSettings(updated);
  }

  @override
  Future<void> resetToDefaults() {
    return _dao.resetSettings();
  }

  AppSettings _fromRow(AppSettingsRow row) {
    final validFirstDay = row.firstDayOfWeek >= 1 && row.firstDayOfWeek <= 7
        ? row.firstDayOfWeek
        : 1;

    return AppSettings(
      themeMode: AppThemeMode.fromStorage(row.themeMode),
      localeCode: AppLocaleCode.fromStorage(row.localeCode),
      firstDayOfWeek: validFirstDay,
      weekendDays: _parseWeekendDays(row.weekendDaysJson),
      showWeekNumbers: row.showWeekNumbers,
      showImportantDatesInMonth: row.showImportantDatesInMonth,
      lockTimezone: row.lockTimezone,
      lockedTimezoneId: row.lockedTimezoneId,
      defaultReminderMinutes: row.defaultReminderMinutes,
      allDayReminderMinutes: row.allDayReminderMinutes,
      notificationsEnabled: row.notificationsEnabled,
      contactsSyncEnabled: row.contactsSyncEnabled,
      holidayCountryCode: row.holidayCountryCode,
      holidaysEnabled: row.holidaysEnabled,
      showIgnoredEvents: row.showIgnoredEvents,
      showTasksInCalendar: row.showTasksInCalendar,
      showNotesInCalendar: row.showNotesInCalendar,
      weatherUseGps: row.weatherUseGps,
      weatherManualCity: row.weatherManualCity,
      weatherManualLat: row.weatherManualLat,
      weatherManualLon: row.weatherManualLon,
      weatherUnit: WeatherUnit.fromStorage(row.weatherUnit),
    );
  }

  AppSettingsTableCompanion _toCompanion(AppSettings settings) {
    final sanitizedWeekendDays = _sanitizeWeekendDays(settings.weekendDays);
    final sanitizedFirstDay =
        settings.firstDayOfWeek >= 1 && settings.firstDayOfWeek <= 7
        ? settings.firstDayOfWeek
        : 1;

    return AppSettingsTableCompanion(
      id: const Value(DatabaseDefaults.singletonRowId),
      themeMode: Value(settings.themeMode.storageValue),
      localeCode: Value(settings.localeCode.storageValue),
      firstDayOfWeek: Value(sanitizedFirstDay),
      weekendDaysJson: Value(jsonEncode(sanitizedWeekendDays)),
      showWeekNumbers: Value(settings.showWeekNumbers),
      showImportantDatesInMonth: Value(settings.showImportantDatesInMonth),
      lockTimezone: Value(settings.lockTimezone),
      lockedTimezoneId: Value(settings.lockedTimezoneId),
      defaultReminderMinutes: Value(settings.defaultReminderMinutes),
      allDayReminderMinutes: Value(settings.allDayReminderMinutes),
      notificationsEnabled: Value(settings.notificationsEnabled),
      contactsSyncEnabled: Value(settings.contactsSyncEnabled),
      holidayCountryCode: Value(settings.holidayCountryCode),
      holidaysEnabled: Value(settings.holidaysEnabled),
      showIgnoredEvents: Value(settings.showIgnoredEvents),
      showTasksInCalendar: Value(settings.showTasksInCalendar),
      showNotesInCalendar: Value(settings.showNotesInCalendar),
      weatherUseGps: Value(settings.weatherUseGps),
      weatherManualCity: Value(settings.weatherManualCity),
      weatherManualLat: Value(settings.weatherManualLat),
      weatherManualLon: Value(settings.weatherManualLon),
      weatherUnit: Value(settings.weatherUnit.storageValue),
    );
  }

  List<int> _parseWeekendDays(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List<Object?>) {
        return _defaultWeekendDays;
      }
      final days = <int>[];
      for (final item in decoded) {
        if (item is int && item >= 1 && item <= 7 && !days.contains(item)) {
          days.add(item);
        }
      }
      return List<int>.unmodifiable(days);
    } on FormatException {
      return _defaultWeekendDays;
    }
  }

  List<int> _sanitizeWeekendDays(List<int> input) {
    final days = <int>[];
    for (final day in input) {
      if (day >= 1 && day <= 7 && !days.contains(day)) {
        days.add(day);
      }
    }
    return days;
  }
}
