// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/notes_table.dart';

/// Image attachments linked to notes (`note_attachments`).
@DataClassName('NoteAttachmentRow')
class NoteAttachments extends Table {
  @override
  String get tableName => 'note_attachments';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Parent note (cascades on note deletion).
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();

  /// Relative path to the locally stored image file.
  TextColumn get filePath => text()();

  /// MIME type (e.g. `image/jpeg`, `image/png`).
  TextColumn get mimeType => text()();

  /// Display order within the note.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Creation timestamp in epoch milliseconds UTC.
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
