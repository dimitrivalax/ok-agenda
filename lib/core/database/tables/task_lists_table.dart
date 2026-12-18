// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';

/// Task lists / categories (`task_lists`).
@DataClassName('TaskListRow')
class TaskLists extends Table {
  @override
  String get tableName => 'task_lists';

  /// UUID v4 identifier (or seeded list identifier).
  TextColumn get id => text()();

  /// List display name (e.g. `Personnel`, `Travail`, `Courses`).
  TextColumn get name => text()();

  /// ARGB color integer.
  IntColumn get colorHex => integer()();

  /// Icon identifier name.
  TextColumn get iconName => text()();

  /// Manual display sort order in the drawer.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Creation timestamp in epoch milliseconds UTC.
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
