// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Tags applied to notes (`note_tags`).
@DataClassName('NoteTagRow')
class NoteTags extends Table {
  @override
  String get tableName => 'note_tags';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Unique tag label.
  TextColumn get name => text().unique()();

  /// ARGB color integer.
  IntColumn get colorHex => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
