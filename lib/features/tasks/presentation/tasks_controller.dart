// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/presentation/tasks_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'tasks_controller.g.dart';

/// Session-persistent controller for the Tasks screen (`/tasks`):
/// active smart view / custom list, grouping, sorting, filters, collapsible sections,
/// and task/list mutations.
@Riverpod(keepAlive: true)
class TasksController extends _$TasksController {
  static const Uuid _uuid = Uuid();

  @override
  TasksUiState build() => const TasksUiState();

  void selectSmartView(TaskSmartView view) {
    final nextCollapsed = Set<String>.of(state.collapsedSectionIds);
    if (view == TaskSmartView.completed) {
      nextCollapsed.remove('date:completed');
    } else {
      nextCollapsed.add('date:completed');
    }
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(
        smartView: view,
        clearSelectedList: true,
      ),
      collapsedSectionIds: nextCollapsed,
    );
  }

  void selectCustomList(String listId) {
    final nextCollapsed = Set<String>.of(state.collapsedSectionIds);
    if (state.selectedListId == null &&
        state.smartView == TaskSmartView.completed) {
      nextCollapsed.add('date:completed');
    }
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(selectedListId: listId),
      collapsedSectionIds: nextCollapsed,
    );
  }

  void setGroupBy(TaskGroupBy groupBy) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(groupBy: groupBy),
    );
  }

  void setSortBy(TaskSortBy sortBy) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(sortBy: sortBy),
    );
  }

  void setShowCompleted(bool show) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(showCompleted: show),
    );
  }

  void setPriorityFilter(EventPriority? priority) {
    state = state.copyWith(
      filterConfig: priority == null
          ? state.filterConfig.copyWith(clearPriorityFilter: true)
          : state.filterConfig.copyWith(priorityFilter: priority),
    );
  }

  void setDueFilter(TaskDueFilter dueFilter) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(dueFilter: dueFilter),
    );
  }

  void toggleSectionCollapsed(String sectionId) {
    final next = Set<String>.of(state.collapsedSectionIds);
    if (!next.remove(sectionId)) {
      next.add(sectionId);
    }
    state = state.copyWith(collapsedSectionIds: next);
  }

  Future<TaskItem> quickAddTask({
    required String title,
    String? description,
    String? listId,
    DateTime? dueAt,
    bool hasDueTime = false,
    DateTime? reminderAt,
    String? rrule,
    EventPriority priority = EventPriority.medium,
    List<String> subtaskTitles = const <String>[],
  }) {
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final effectiveListId = listId ?? state.selectedListId;
    final taskId = _uuid.v4();
    final subtasks = <SubTask>[
      for (var i = 0; i < subtaskTitles.length; i++)
        if (subtaskTitles[i].trim().isNotEmpty)
          SubTask(
            id: _uuid.v4(),
            taskId: taskId,
            title: subtaskTitles[i].trim(),
            isCompleted: false,
            sortOrder: i,
          ),
    ];
    final task = TaskItem(
      id: taskId,
      listId: effectiveListId,
      title: title.trim(),
      description: description?.trim().isEmpty == true
          ? null
          : description?.trim(),
      dueAt: dueAt?.toUtc(),
      hasDueTime: hasDueTime && dueAt != null,
      reminderAt: reminderAt?.toUtc(),
      rrule: rrule,
      priority: priority,
      createdAt: nowUtc,
      updatedAt: nowUtc,
      subtasks: subtasks,
    );
    return ref.read(taskRepositoryProvider).saveTask(task);
  }

  Future<TaskCompletionResult?> toggleTaskCompleted(String taskId) {
    return ref.read(taskRepositoryProvider).toggleTaskCompleted(taskId);
  }

  Future<void> undoTaskCompletion(TaskCompletionResult result) {
    return ref.read(taskRepositoryProvider).undoTaskCompletion(result);
  }

  Future<void> postponeTask(
    String taskId,
    DateTime newDueAt, {
    bool? hasDueTime,
  }) {
    return ref
        .read(taskRepositoryProvider)
        .postponeTask(taskId, newDueAt, hasDueTime: hasDueTime);
  }

  Future<void> moveTaskToList(String taskId, String? listId) {
    return ref.read(taskRepositoryProvider).moveTaskToList(taskId, listId);
  }

  Future<TaskItem?> deleteTask(String taskId) {
    return ref.read(taskRepositoryProvider).deleteTask(taskId);
  }

  Future<void> restoreTask(TaskItem snapshot) {
    return ref.read(taskRepositoryProvider).restoreTask(snapshot);
  }

  Future<TaskList> saveTaskList({
    String? id,
    required String name,
    required int colorHex,
    required String iconName,
    int sortOrder = 0,
    DateTime? createdAt,
  }) {
    final nowUtc = ref.read(clockProvider).now().toUtc();
    return ref
        .read(taskRepositoryProvider)
        .saveTaskList(
          TaskList(
            id: id ?? _uuid.v4(),
            name: name.trim(),
            colorHex: colorHex,
            iconName: iconName,
            sortOrder: sortOrder,
            createdAt: (createdAt ?? nowUtc).toUtc(),
          ),
        );
  }

  Future<void> deleteTaskList(String listId, {bool deleteTasks = false}) async {
    await ref
        .read(taskRepositoryProvider)
        .deleteTaskList(listId, deleteTasks: deleteTasks);
    if (state.selectedListId == listId) {
      selectSmartView(TaskSmartView.all);
    }
  }
}

/// Reactive stream of all custom [TaskList]s.
@riverpod
Stream<List<TaskList>> taskLists(Ref ref) {
  return ref.watch(taskRepositoryProvider).watchTaskLists();
}

/// Reactive stream of all [TaskItem]s (with subtasks hydrated).
@riverpod
Stream<List<TaskItem>> allTasks(Ref ref) {
  return ref.watch(taskRepositoryProvider).watchAllTasks();
}

/// Reactive stream of a single [TaskItem] (with subtasks) for `TaskDetailScreen`.
@riverpod
Stream<TaskItem?> taskDetail(Ref ref, String taskId) {
  return ref.watch(taskRepositoryProvider).watchTaskById(taskId);
}

/// Derived grouped & sorted [TaskSection]s for `TasksScreen`.
@riverpod
List<TaskSection> taskSections(Ref ref) {
  final tasks = ref.watch(allTasksProvider).asData?.value ?? const <TaskItem>[];
  final lists =
      ref.watch(taskListsProvider).asData?.value ?? const <TaskList>[];
  final uiState = ref.watch(tasksControllerProvider);
  final now = ref.watch(clockProvider).now();
  return TaskGroupingEngine.buildSections(
    allTasks: tasks,
    lists: lists,
    config: uiState.filterConfig,
    now: now,
  );
}

/// Derived counts for `TaskListsDrawer`.
@riverpod
TaskViewCounts taskViewCounts(Ref ref) {
  final tasks = ref.watch(allTasksProvider).asData?.value ?? const <TaskItem>[];
  final now = ref.watch(clockProvider).now();
  return TaskGroupingEngine.computeCounts(tasks, now);
}
