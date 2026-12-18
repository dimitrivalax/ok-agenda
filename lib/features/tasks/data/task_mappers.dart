// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

/// Bidirectional mappers between Drift rows (`TaskListRow`, `TaskRow`, `SubtaskRow`)
/// and pure domain models (`TaskList`, `TaskItem`, `SubTask`).
abstract final class TaskMappers {
  static TaskList taskListFromRow(TaskListRow row) {
    return TaskList(
      id: row.id,
      name: row.name,
      colorHex: row.colorHex,
      iconName: row.iconName,
      sortOrder: row.sortOrder,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
    );
  }

  static TaskListsCompanion taskListToCompanion(TaskList list) {
    return TaskListsCompanion(
      id: Value(list.id),
      name: Value(list.name),
      colorHex: Value(list.colorHex),
      iconName: Value(list.iconName),
      sortOrder: Value(list.sortOrder),
      createdAt: Value(list.createdAt.toUtc().millisecondsSinceEpoch),
    );
  }

  static SubTask subtaskFromRow(SubtaskRow row) {
    return SubTask(
      id: row.id,
      taskId: row.taskId,
      title: row.title,
      isCompleted: row.isCompleted,
      sortOrder: row.sortOrder,
    );
  }

  static SubtasksCompanion subtaskToCompanion(SubTask subtask) {
    return SubtasksCompanion(
      id: Value(subtask.id),
      taskId: Value(subtask.taskId),
      title: Value(subtask.title),
      isCompleted: Value(subtask.isCompleted),
      sortOrder: Value(subtask.sortOrder),
    );
  }

  static TaskItem taskFromRow(
    TaskRow row, {
    List<SubTask> subtasks = const <SubTask>[],
  }) {
    return TaskItem(
      id: row.id,
      listId: row.listId,
      title: row.title,
      description: row.description,
      isCompleted: row.isCompleted,
      completedAt: row.completedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.completedAt!, isUtc: true)
          : null,
      dueAt: row.dueAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.dueAt!, isUtc: true)
          : null,
      hasDueTime: row.hasDueTime,
      reminderAt: row.reminderAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.reminderAt!, isUtc: true)
          : null,
      notificationId: row.notificationId,
      rrule: row.rrule,
      priority: EventPriority.fromStorage(row.priority),
      sortOrder: row.sortOrder,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
      subtasks: subtasks,
    );
  }

  static TasksCompanion taskToCompanion(TaskItem task) {
    return TasksCompanion(
      id: Value(task.id),
      listId: Value(task.listId),
      title: Value(task.title),
      description: Value(task.description),
      isCompleted: Value(task.isCompleted),
      completedAt: Value(task.completedAt?.toUtc().millisecondsSinceEpoch),
      dueAt: Value(task.dueAt?.toUtc().millisecondsSinceEpoch),
      hasDueTime: Value(task.hasDueTime),
      reminderAt: Value(task.reminderAt?.toUtc().millisecondsSinceEpoch),
      notificationId: Value(task.notificationId),
      rrule: Value(task.rrule),
      priority: Value(task.priority.storageValue),
      sortOrder: Value(task.sortOrder),
      createdAt: Value(task.createdAt.toUtc().millisecondsSinceEpoch),
      updatedAt: Value(task.updatedAt.toUtc().millisecondsSinceEpoch),
    );
  }
}
