// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/events_table.dart';
import 'package:ok_agenda/core/database/tables/note_folders_table.dart';

/// Structured rich notes with optional calendar reminders and event links (`notes`).
@DataClassName('NoteRow')
@TableIndex(name: 'idx_notes_is_pinned', columns: {#isPinned})
@TableIndex(name: 'idx_notes_reminder_at', columns: {#reminderAt})
@TableIndex(name: 'idx_notes_updated_at', columns: {#updatedAt})
class Notes extends Table {
  @override
  String get tableName => 'notes';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Optional parent folder (set to null if folder is deleted).
  TextColumn get folderId => text().nullable().references(
    NoteFolders,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Note title.
  TextColumn get title => text()();

  /// Structured JSON document (list of typed `NoteBlock` items).
  TextColumn get contentJson => text()();

  /// Plain-text projection maintained on every save for preview and search.
  TextColumn get plainText => text()();

  /// Optional accent color in ARGB format.
  IntColumn get colorHex => integer().nullable()();

  /// Whether the note is pinned at the top of the list.
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  /// Optional reminder timestamp in epoch milliseconds UTC.
  IntColumn get reminderAt => integer().nullable()();

  /// Optional RFC 5545 recurrence rule for the note reminder.
  TextColumn get reminderRrule => text().nullable()();

  /// Whether the note appears in the calendar when a reminder or linked date is set.
  BoolColumn get showInCalendar =>
      boolean().withDefault(const Constant(true))();

  /// Optional local notification identifier.
  IntColumn get notificationId => integer().nullable()();

  /// Optional link to an event (`events.id`), cleared if the event is deleted.
  TextColumn get linkedEventId =>
      text().nullable().references(Events, #id, onDelete: KeyAction.setNull)();

  /// Optional linked date (epoch ms start of day) without requiring an audible reminder.
  IntColumn get linkedDate => integer().nullable()();

  /// Soft-archive / trash flag.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// Creation timestamp in epoch milliseconds UTC.
  IntColumn get createdAt => integer()();

  /// Last update timestamp in epoch milliseconds UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
