// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/events_table.dart';

/// Multi-reminders attached to local events (`reminders`).
@DataClassName('ReminderRow')
class Reminders extends Table {
  @override
  String get tableName => 'reminders';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Associated event (deleted automatically when parent event is deleted).
  TextColumn get eventId =>
      text().references(Events, #id, onDelete: KeyAction.cascade)();

  /// Offset in minutes before event start (`0`, `5`, `10`, `15`, `30`, `60`, `1440`, or custom).
  IntColumn get minutesBefore => integer()();

  /// Unique integer notification identifier for `flutter_local_notifications`.
  IntColumn get notificationId => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
