// SPDX-License-Identifier: EUPL-1.2

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';

part 'task_models.freezed.dart';

/// Custom task list / category (`task_lists` table).
@freezed
abstract class TaskList with _$TaskList {
  const factory TaskList({
    required String id,
    required String name,
    required int colorHex,
    required String iconName,
    @Default(0) int sortOrder,
    required DateTime createdAt,
  }) = _TaskList;
}

/// Individual checklist step decomposing a [TaskItem] (`subtasks` table).
@freezed
abstract class SubTask with _$SubTask {
  const factory SubTask({
    required String id,
    required String taskId,
    required String title,
    @Default(false) bool isCompleted,
    @Default(0) int sortOrder,
  }) = _SubTask;
}

/// Domain model for a to-do task (`tasks` table + hydrated `subtasks`).
@freezed
abstract class TaskItem with _$TaskItem {
  const TaskItem._();

  const factory TaskItem({
    required String id,
    String? listId,
    required String title,
    String? description,
    @Default(false) bool isCompleted,
    DateTime? completedAt,
    DateTime? dueAt,
    @Default(false) bool hasDueTime,
    DateTime? reminderAt,
    int? notificationId,
    String? rrule,
    @Default(EventPriority.medium) EventPriority priority,
    @Default(0) int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(<SubTask>[]) List<SubTask> subtasks,
  }) = _TaskItem;

  /// Whether this task defines an RFC 5545 recurrence rule.
  bool get isRecurring => rrule != null && rrule!.trim().isNotEmpty;

  /// Whether this task has at least one subtask.
  bool get hasSubtasks => subtasks.isNotEmpty;

  /// Total number of subtasks.
  int get totalSubtaskCount => subtasks.length;

  /// Number of completed subtasks.
  int get completedSubtaskCount =>
      subtasks.where((subtask) => subtask.isCompleted).length;
}

/// Outcome of toggling a task's completion state, carrying any automatically
/// spawned next occurrence so `Undo` can revert the operation atomically.
final class TaskCompletionResult {
  const TaskCompletionResult({
    required this.task,
    this.nextRecurringTask,
    this.previousCompletedAt,
  });

  final TaskItem task;
  final TaskItem? nextRecurringTask;
  final DateTime? previousCompletedAt;
}
