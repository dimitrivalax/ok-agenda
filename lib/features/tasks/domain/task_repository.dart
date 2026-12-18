// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/tasks/domain/task_models.dart';

/// Domain repository contract for custom task lists, tasks, subtasks,
/// recurring completion, reminders, and conversion to calendar events.
abstract interface class TaskRepository {
  // ---------------------------------------------------------------------------
  // Task lists
  // ---------------------------------------------------------------------------

  Stream<List<TaskList>> watchTaskLists();

  Future<List<TaskList>> getTaskLists();

  Future<TaskList> saveTaskList(TaskList list);

  /// Deletes a custom task list. When [deleteTasks] is `false` (default),
  /// associated tasks become uncategorized (`list_id = null`) without data loss.
  Future<void> deleteTaskList(String listId, {bool deleteTasks = false});

  // ---------------------------------------------------------------------------
  // Tasks
  // ---------------------------------------------------------------------------

  /// Watches all tasks with their [TaskItem.subtasks] hydrated reactively.
  Stream<List<TaskItem>> watchAllTasks();

  /// Watches a single task by [taskId] with its [TaskItem.subtasks] hydrated.
  Stream<TaskItem?> watchTaskById(String taskId);

  /// Loads a single task once (with subtasks).
  Future<TaskItem?> getTaskById(String taskId);

  /// Creates or updates a task (and its subtasks) and synchronizes local notifications.
  Future<TaskItem> saveTask(TaskItem task);

  /// Toggles completion of [taskId].
  ///
  /// When completing a recurring task (`rrule != null`), marks the current task
  /// completed and automatically generates the next occurrence via `RruleEngine`
  /// with reset subtasks and shifted reminder.
  Future<TaskCompletionResult?> toggleTaskCompleted(
    String taskId, {
    bool? forceCompleted,
  });

  /// Reverts a [TaskCompletionResult] triggered by `Undo`: unchecks the completed
  /// task and deletes any automatically spawned next recurring occurrence.
  Future<void> undoTaskCompletion(TaskCompletionResult result);

  /// Updates a task's due date/time (preserving relative reminder offset when present).
  Future<void> postponeTask(
    String taskId,
    DateTime newDueAt, {
    bool? hasDueTime,
  });

  /// Moves a task to another list (or `null` for uncategorized).
  Future<void> moveTaskToList(String taskId, String? listId);

  /// Deletes a task (cascading to subtasks), cancels its local notification,
  /// and returns a full snapshot so `Undo` can restore it via [restoreTask].
  Future<TaskItem?> deleteTask(String taskId);

  /// Restores a previously deleted task snapshot (including subtasks and notifications).
  Future<void> restoreTask(TaskItem snapshot);

  /// Duplicates a task and its subtasks into a new incomplete task.
  Future<TaskItem?> duplicateTask(String taskId);

  /// Converts a task into a [CalendarEvent] and returns the created event ID.
  Future<String?> convertTaskToEvent(String taskId, {String? calendarId});

  // ---------------------------------------------------------------------------
  // Subtasks
  // ---------------------------------------------------------------------------

  Future<SubTask> addSubtask(String taskId, String title);

  Future<void> toggleSubtask(String subtaskId, {required bool isCompleted});

  Future<void> updateSubtaskTitle(String subtaskId, String title);

  Future<void> deleteSubtask(String subtaskId);

  Future<void> reorderSubtasks(String taskId, List<String> orderedSubtaskIds);
}
