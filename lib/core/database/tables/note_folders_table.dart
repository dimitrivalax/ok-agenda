// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Folders organizing notes (`note_folders`).
@DataClassName('NoteFolderRow')
class NoteFolders extends Table {
  @override
  String get tableName => 'note_folders';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Folder display name.
  TextColumn get name => text()();

  /// ARGB color integer.
  IntColumn get colorHex => integer()();

  /// Display order.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
