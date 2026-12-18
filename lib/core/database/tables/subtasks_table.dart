// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/tasks_table.dart';

/// Subtasks decomposing a parent task (`subtasks`).
@DataClassName('SubtaskRow')
class Subtasks extends Table {
  @override
  String get tableName => 'subtasks';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Parent task (deleted automatically when parent task is deleted).
  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();

  /// Step title.
  TextColumn get title => text()();

  /// Completion state.
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  /// Display order within the parent task.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
