// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/tables/tables.dart';

part 'task_dao.g.dart';

/// Reactive DAO for task lists, tasks, and subtasks.
@DriftAccessor(tables: [TaskLists, Tasks, Subtasks])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  // ---------------------------------------------------------------------------
  // Task lists
  // ---------------------------------------------------------------------------

  Stream<List<TaskListRow>> watchTaskLists() {
    return (select(taskLists)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.createdAt),
        ]))
        .watch();
  }

  Future<List<TaskListRow>> getTaskLists() {
    return (select(taskLists)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.createdAt),
        ]))
        .get();
  }

  Future<void> upsertTaskList(TaskListsCompanion entry) {
    return into(taskLists).insertOnConflictUpdate(entry);
  }

  Future<int> deleteTaskList(String id) {
    return (delete(taskLists)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Tasks
  // ---------------------------------------------------------------------------

  Stream<List<TaskRow>> watchTasks({String? listId, bool? isCompleted}) {
    final query = select(tasks);
    if (listId != null || isCompleted != null) {
      query.where((t) {
        Expression<bool> predicate = const Constant(true);
        if (listId != null) {
          predicate = predicate & t.listId.equals(listId);
        }
        if (isCompleted != null) {
          predicate = predicate & t.isCompleted.equals(isCompleted);
        }
        return predicate;
      });
    }
    query.orderBy([
      (t) => OrderingTerm(expression: t.isCompleted),
      (t) => OrderingTerm(expression: t.sortOrder),
      (t) => OrderingTerm(expression: t.dueAt),
      (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
    ]);
    return query.watch();
  }

  Stream<List<TaskRow>> watchTasksInRange(int rangeStartMs, int rangeEndMs) {
    return (select(tasks)
          ..where(
            (t) =>
                t.dueAt.isNotNull() &
                t.dueAt.isBiggerOrEqualValue(rangeStartMs) &
                t.dueAt.isSmallerOrEqualValue(rangeEndMs),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.dueAt)]))
        .watch();
  }

  Stream<TaskRow?> watchTaskById(String id) {
    return (select(tasks)..where((t) => t.id.equals(id))).watch().map(
      (rows) => rows.isEmpty ? null : rows.single,
    );
  }

  Future<TaskRow?> getTaskById(String id) {
    return (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<TaskRow>> getTasksWithReminders() {
    return (select(tasks)
          ..where((t) => t.isCompleted.equals(false) & t.reminderAt.isNotNull())
          ..orderBy([(t) => OrderingTerm(expression: t.reminderAt)]))
        .get();
  }

  Future<void> upsertTask(TasksCompanion entry) {
    return into(tasks).insertOnConflictUpdate(entry);
  }

  Future<int> setTaskCompleted(
    String id, {
    required bool isCompleted,
    required int updatedAtMs,
    int? completedAtMs,
  }) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isCompleted: Value(isCompleted),
        completedAt: Value(isCompleted ? completedAtMs : null),
        updatedAt: Value(updatedAtMs),
      ),
    );
  }

  Future<int> deleteTask(String id) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteTasksForList(String listId) {
    return (delete(tasks)..where((t) => t.listId.equals(listId))).go();
  }

  Future<List<TaskRow>> getTasksForList(String listId) {
    return (select(tasks)..where((t) => t.listId.equals(listId))).get();
  }

  // ---------------------------------------------------------------------------
  // Subtasks
  // ---------------------------------------------------------------------------

  Stream<List<SubtaskRow>> watchSubtasksForTask(String taskId) {
    return (select(subtasks)
          ..where((t) => t.taskId.equals(taskId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .watch();
  }

  Future<List<SubtaskRow>> getSubtasksForTask(String taskId) {
    return (select(subtasks)
          ..where((t) => t.taskId.equals(taskId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  Stream<List<SubtaskRow>> watchAllSubtasks() {
    return (select(subtasks)..orderBy([
          (t) => OrderingTerm(expression: t.taskId),
          (t) => OrderingTerm(expression: t.sortOrder),
        ]))
        .watch();
  }

  Future<SubtaskRow?> getSubtaskById(String id) {
    return (select(subtasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> replaceSubtasksForTask(
    String taskId,
    List<SubtasksCompanion> entries,
  ) {
    return transaction(() async {
      await (delete(subtasks)..where((t) => t.taskId.equals(taskId))).go();
      if (entries.isNotEmpty) {
        await batch((b) {
          b.insertAll(subtasks, entries);
        });
      }
    });
  }

  Future<void> upsertSubtask(SubtasksCompanion entry) {
    return into(subtasks).insertOnConflictUpdate(entry);
  }

  Future<int> deleteSubtask(String id) {
    return (delete(subtasks)..where((t) => t.id.equals(id))).go();
  }
}
