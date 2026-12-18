// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Local calendars and cached preferences for native calendars (`local_calendars`).
@DataClassName('LocalCalendarRow')
class LocalCalendars extends Table {
  @override
  String get tableName => 'local_calendars';

  /// UUID for a local calendar or `native:<nativeCalendarId>`.
  TextColumn get id => text()();

  /// Display name (default seeded calendar: `Mon agenda`).
  TextColumn get name => text()();

  /// ARGB color integer (e.g. `0xFF2F7CF6`).
  IntColumn get colorHex => integer()();

  /// Calendar source type: `local` or `native`.
  TextColumn get sourceType => text()();

  /// Native OS calendar identifier when [sourceType] is `native`.
  TextColumn get nativeCalendarId => text().nullable()();

  /// Native account name (e.g. `user@gmail.com`) when [sourceType] is `native`.
  TextColumn get accountName => text().nullable()();

  /// Whether events from this calendar are visible in calendar views.
  BoolColumn get isVisible => boolean().withDefault(const Constant(true))();

  /// Whether this calendar is selected by default when creating events.
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  /// Whether this calendar is read-only (e.g. subscribed native calendars).
  BoolColumn get isReadOnly => boolean().withDefault(const Constant(false))();

  /// Creation timestamp in epoch milliseconds UTC.
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
