// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/note_tags_table.dart';
import 'package:ok_agenda/core/database/tables/notes_table.dart';

/// Join table linking notes and tags (`note_tag_links`).
@DataClassName('NoteTagLinkRow')
class NoteTagLinks extends Table {
  @override
  String get tableName => 'note_tag_links';

  /// Note identifier (cascades on note deletion).
  TextColumn get noteId =>
      text().references(Notes, #id, onDelete: KeyAction.cascade)();

  /// Tag identifier (cascades on tag deletion).
  TextColumn get tagId =>
      text().references(NoteTags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {noteId, tagId};
}
