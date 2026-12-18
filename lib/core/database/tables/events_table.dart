// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/local_calendars_table.dart';

/// Local events and mirrored cache of native OS events (`events`).
@DataClassName('EventRow')
@TableIndex(name: 'idx_events_native_event_id', columns: {#nativeEventId})
@TableIndex(name: 'idx_events_start_at', columns: {#startAt})
@TableIndex(name: 'idx_events_end_at', columns: {#endAt})
class Events extends Table {
  @override
  String get tableName => 'events';

  /// Local UUID v4 identifier.
  TextColumn get id => text()();

  /// Parent calendar reference.
  TextColumn get calendarId =>
      text().references(LocalCalendars, #id, onDelete: KeyAction.cascade)();

  /// Native OS event identifier when synchronized from a native calendar.
  TextColumn get nativeEventId => text().nullable()();

  /// Event category: `defaultEvent`, `birthday`, or `importantDay`.
  TextColumn get eventType =>
      text().withDefault(const Constant('defaultEvent'))();

  /// Event title.
  TextColumn get title => text()();

  /// Optional emoji/icon chosen in the title field.
  TextColumn get emoji => text().nullable()();

  /// Optional free-form description.
  TextColumn get description => text().nullable()();

  /// Optional event location / address.
  TextColumn get location => text().nullable()();

  /// Whether this event spans the entire day.
  BoolColumn get isAllDay => boolean().withDefault(const Constant(false))();

  /// Start timestamp in epoch milliseconds UTC.
  IntColumn get startAt => integer()();

  /// End timestamp in epoch milliseconds UTC.
  IntColumn get endAt => integer()();

  /// IANA timezone identifier (e.g. `Europe/Paris`).
  TextColumn get timezoneId => text()();

  /// Optional RFC 5545 recurrence rule (e.g. `FREQ=YEARLY;INTERVAL=1`).
  TextColumn get rrule => text().nullable()();

  /// Optional JSON array of excluded occurrence dates (`YYYY-MM-DD`).
  TextColumn get exdatesJson => text().nullable()();

  /// Priority level: `low`, `medium`, or `high`.
  TextColumn get priority => text().withDefault(const Constant('medium'))();

  /// Optional relative path to an attached image in app storage.
  TextColumn get imagePath => text().nullable()();

  /// Optional JSON array of attendees `[{name, email, status}]`.
  TextColumn get attendeesJson => text().nullable()();

  /// Whether the event is declined/ignored.
  BoolColumn get isIgnored => boolean().withDefault(const Constant(false))();

  /// Soft-delete flag used during sync reconciliation.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// Last update timestamp in epoch milliseconds UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
