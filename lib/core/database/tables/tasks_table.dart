// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/tables/task_lists_table.dart';

/// To-do tasks (`tasks`).
@DataClassName('TaskRow')
@TableIndex(name: 'idx_tasks_is_completed', columns: {#isCompleted})
@TableIndex(name: 'idx_tasks_due_at', columns: {#dueAt})
class Tasks extends Table {
  @override
  String get tableName => 'tasks';

  /// UUID v4 identifier.
  TextColumn get id => text()();

  /// Optional parent list (set to null if list is deleted).
  TextColumn get listId => text().nullable().references(
    TaskLists,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Task title.
  TextColumn get title => text()();

  /// Optional task description / plan.
  TextColumn get description => text().nullable()();

  /// Completion status.
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  /// Completion timestamp in epoch milliseconds UTC.
  IntColumn get completedAt => integer().nullable()();

  /// Optional due date/time in epoch milliseconds UTC (`null` = "No date" group).
  IntColumn get dueAt => integer().nullable()();

  /// Whether a specific due time was explicitly set.
  BoolColumn get hasDueTime => boolean().withDefault(const Constant(false))();

  /// Optional local reminder timestamp in epoch milliseconds UTC.
  IntColumn get reminderAt => integer().nullable()();

  /// Optional local notification identifier.
  IntColumn get notificationId => integer().nullable()();

  /// Optional RFC 5545 recurrence rule for recurring tasks.
  TextColumn get rrule => text().nullable()();

  /// Priority level: `low`, `medium`, or `high`.
  TextColumn get priority => text().withDefault(const Constant('medium'))();

  /// Manual sort order.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Creation timestamp in epoch milliseconds UTC.
  IntColumn get createdAt => integer()();

  /// Last update timestamp in epoch milliseconds UTC.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
