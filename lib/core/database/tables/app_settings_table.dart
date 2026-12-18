// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Singleton application settings table (`app_settings`, row `id = 1`).
@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  /// Singleton primary key (`1`).
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Theme mode: `system`, `light`, or `dark`.
  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  /// UI locale code: `fr` or `en`.
  TextColumn get localeCode => text().withDefault(const Constant('fr'))();

  /// First day of week (`1` = Monday, `6` = Saturday, `7` = Sunday).
  IntColumn get firstDayOfWeek => integer().withDefault(const Constant(1))();

  /// JSON array of ISO weekday integers considered weekend days (default `[6,7]`).
  TextColumn get weekendDaysJson =>
      text().withDefault(const Constant('[6,7]'))();

  /// Whether ISO week numbers are displayed in month view.
  BoolColumn get showWeekNumbers =>
      boolean().withDefault(const Constant(false))();

  /// Whether important dates and holidays are highlighted in month view.
  BoolColumn get showImportantDatesInMonth =>
      boolean().withDefault(const Constant(true))();

  /// Whether events are displayed in a locked timezone instead of local device timezone.
  BoolColumn get lockTimezone => boolean().withDefault(const Constant(false))();

  /// Optional locked IANA timezone identifier.
  TextColumn get lockedTimezoneId => text().nullable()();

  /// Default reminder offset in minutes for timed events.
  IntColumn get defaultReminderMinutes =>
      integer().withDefault(const Constant(10))();

  /// Default reminder offset in minutes for all-day events (`540` = 09:00 same day).
  IntColumn get allDayReminderMinutes =>
      integer().withDefault(const Constant(540))();

  /// Global local notifications toggle.
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Contacts birthdays and attendee enrichment toggle.
  BoolColumn get contactsSyncEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Country code for national holidays (default `'FR'`).
  TextColumn get holidayCountryCode =>
      text().withDefault(const Constant('FR'))();

  /// Whether public holidays are displayed.
  BoolColumn get holidaysEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Whether ignored/declined events remain visible.
  BoolColumn get showIgnoredEvents =>
      boolean().withDefault(const Constant(true))();

  /// Whether due tasks are shown in calendar views.
  BoolColumn get showTasksInCalendar =>
      boolean().withDefault(const Constant(true))();

  /// Whether notes with reminders/linked dates are shown in calendar views.
  BoolColumn get showNotesInCalendar =>
      boolean().withDefault(const Constant(true))();

  /// Whether weather uses GPS location (`true`) or a manual city (`false`).
  BoolColumn get weatherUseGps => boolean().withDefault(const Constant(true))();

  /// Optional manual weather city name.
  TextColumn get weatherManualCity => text().nullable()();

  /// Optional manual weather latitude.
  RealColumn get weatherManualLat => real().nullable()();

  /// Optional manual weather longitude.
  RealColumn get weatherManualLon => real().nullable()();

  /// Temperature unit: `celsius` or `fahrenheit`.
  TextColumn get weatherUnit => text().withDefault(const Constant('celsius'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
