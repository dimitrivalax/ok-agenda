// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

/// Filter, grouping, and sorting configuration for [TaskGroupingEngine].
final class TaskFilterConfig {
  const TaskFilterConfig({
    this.smartView = TaskSmartView.all,
    this.selectedListId,
    this.showCompleted = true,
    this.priorityFilter,
    this.dueFilter = TaskDueFilter.all,
    this.groupBy = TaskGroupBy.date,
    this.sortBy = TaskSortBy.dueDate,
  });

  final TaskSmartView smartView;

  /// When non-null, scopes tasks to this custom list instead of [smartView].
  final String? selectedListId;
  final bool showCompleted;
  final EventPriority? priorityFilter;
  final TaskDueFilter dueFilter;
  final TaskGroupBy groupBy;
  final TaskSortBy sortBy;

  TaskFilterConfig copyWith({
    TaskSmartView? smartView,
    String? selectedListId,
    bool clearSelectedList = false,
    bool? showCompleted,
    EventPriority? priorityFilter,
    bool clearPriorityFilter = false,
    TaskDueFilter? dueFilter,
    TaskGroupBy? groupBy,
    TaskSortBy? sortBy,
  }) {
    return TaskFilterConfig(
      smartView: smartView ?? this.smartView,
      selectedListId: clearSelectedList
          ? null
          : (selectedListId ?? this.selectedListId),
      showCompleted: showCompleted ?? this.showCompleted,
      priorityFilter: clearPriorityFilter
          ? null
          : (priorityFilter ?? this.priorityFilter),
      dueFilter: dueFilter ?? this.dueFilter,
      groupBy: groupBy ?? this.groupBy,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

/// A collapsible section of grouped [TaskItem]s produced by [TaskGroupingEngine].
final class TaskSection {
  const TaskSection({
    required this.id,
    required this.tasks,
    this.dateBucket,
    this.listId,
    this.priority,
    this.isCompletedSection = false,
    this.defaultCollapsed = false,
  });

  /// Stable identifier for persisting collapse state across rebuilds.
  final String id;
  final List<TaskItem> tasks;
  final TaskDateBucket? dateBucket;
  final String? listId;
  final EventPriority? priority;
  final bool isCompletedSection;
  final bool defaultCollapsed;
}

/// Live counts displayed in `TaskListsDrawer`.
final class TaskViewCounts {
  const TaskViewCounts({
    required this.allActive,
    required this.today,
    required this.scheduled,
    required this.completed,
    required this.byListId,
  });

  final int allActive;
  final int today;
  final int scheduled;
  final int completed;
  final Map<String, int> byListId;
}

/// Pure Dart engine responsible for filtering, date-bucketing, grouping, and sorting tasks
/// (`07-SPEC-A-FAIRE.md` sections 1 & 2, `10-STRATEGIE-TESTS.md` section 2.2).
abstract final class TaskGroupingEngine {
  /// Returns the local calendar date representing a task's due date.
  ///
  /// Date-only tasks (`hasDueTime == false`) are stored as UTC midnight floating
  /// calendar dates `(year, month, day)`. Timed tasks are converted to local time.
  static DateTime? dueLocalDay(TaskItem task) {
    final due = task.dueAt;
    if (due == null) {
      return null;
    }
    if (!task.hasDueTime) {
      final utc = due.toUtc();
      return DateTime(utc.year, utc.month, utc.day);
    }
    final local = due.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Whether an incomplete task is overdue relative to [now].
  static bool isOverdue(TaskItem task, DateTime now) {
    if (task.isCompleted || task.dueAt == null) {
      return false;
    }
    final todayDay = DateTime(now.year, now.month, now.day);
    final taskDay = dueLocalDay(task)!;
    if (!task.hasDueTime) {
      return taskDay.isBefore(todayDay);
    }
    return task.dueAt!.toUtc().isBefore(now.toUtc());
  }

  /// Classifies [task] into its [TaskDateBucket] relative to [now].
  static TaskDateBucket classifyDateBucket(TaskItem task, DateTime now) {
    if (task.isCompleted) {
      return TaskDateBucket.completed;
    }
    final taskDay = dueLocalDay(task);
    if (taskDay == null) {
      return TaskDateBucket.noDate;
    }
    final todayDay = DateTime(now.year, now.month, now.day);
    final tomorrowDay = DateTime(now.year, now.month, now.day + 1);

    if (isOverdue(task, now)) {
      return TaskDateBucket.overdue;
    }
    if (taskDay == todayDay) {
      return TaskDateBucket.today;
    }
    if (taskDay == tomorrowDay) {
      return TaskDateBucket.tomorrow;
    }
    return TaskDateBucket.upcoming;
  }

  /// Computes sidebar badge counts for all smart views and custom lists.
  static TaskViewCounts computeCounts(List<TaskItem> allTasks, DateTime now) {
    var allActive = 0;
    var today = 0;
    var scheduled = 0;
    var completed = 0;
    final byListId = <String, int>{};

    for (final task in allTasks) {
      if (task.isCompleted) {
        completed++;
        continue;
      }
      allActive++;
      if (task.listId != null && task.listId!.isNotEmpty) {
        byListId[task.listId!] = (byListId[task.listId!] ?? 0) + 1;
      }
      if (task.dueAt != null) {
        scheduled++;
        final bucket = classifyDateBucket(task, now);
        if (bucket == TaskDateBucket.overdue ||
            bucket == TaskDateBucket.today) {
          today++;
        }
      }
    }

    return TaskViewCounts(
      allActive: allActive,
      today: today,
      scheduled: scheduled,
      completed: completed,
      byListId: byListId,
    );
  }

  /// Filters, groups, and sorts [allTasks] according to [config] and [now].
  static List<TaskSection> buildSections({
    required List<TaskItem> allTasks,
    required List<TaskList> lists,
    required TaskFilterConfig config,
    required DateTime now,
  }) {
    final isCompletedView =
        config.selectedListId == null &&
        config.smartView == TaskSmartView.completed;

    final filtered = allTasks.where((task) {
      // 1. Scope by selected custom list or smart view.
      if (config.selectedListId != null) {
        if (task.listId != config.selectedListId) {
          return false;
        }
        if (task.isCompleted && !config.showCompleted) {
          return false;
        }
      } else {
        switch (config.smartView) {
          case TaskSmartView.all:
            if (task.isCompleted && !config.showCompleted) {
              return false;
            }
          case TaskSmartView.today:
            if (task.isCompleted) {
              return false;
            }
            final bucket = classifyDateBucket(task, now);
            if (bucket != TaskDateBucket.overdue &&
                bucket != TaskDateBucket.today) {
              return false;
            }
          case TaskSmartView.scheduled:
            if (task.isCompleted || task.dueAt == null) {
              return false;
            }
          case TaskSmartView.completed:
            if (!task.isCompleted) {
              return false;
            }
        }
      }

      // 2. Priority filter.
      if (config.priorityFilter != null &&
          task.priority != config.priorityFilter) {
        return false;
      }

      // 3. Due date presence filter.
      switch (config.dueFilter) {
        case TaskDueFilter.all:
          break;
        case TaskDueFilter.withDueDate:
          if (task.dueAt == null) {
            return false;
          }
        case TaskDueFilter.withoutDueDate:
          if (task.dueAt != null) {
            return false;
          }
      }

      return true;
    }).toList();

    if (filtered.isEmpty) {
      return const <TaskSection>[];
    }

    if (isCompletedView) {
      final sorted = sortTasks(filtered, config.sortBy);
      return <TaskSection>[
        TaskSection(
          id: 'date:completed',
          tasks: sorted,
          dateBucket: TaskDateBucket.completed,
          isCompletedSection: true,
          defaultCollapsed: false,
        ),
      ];
    }

    final activeTasks = filtered.where((t) => !t.isCompleted).toList();
    final completedTasks = filtered.where((t) => t.isCompleted).toList();
    final sections = <TaskSection>[];

    switch (config.groupBy) {
      case TaskGroupBy.date:
        final buckets = <TaskDateBucket, List<TaskItem>>{
          for (final bucket in <TaskDateBucket>[
            TaskDateBucket.overdue,
            TaskDateBucket.today,
            TaskDateBucket.tomorrow,
            TaskDateBucket.upcoming,
            TaskDateBucket.noDate,
          ])
            bucket: <TaskItem>[],
        };
        for (final task in activeTasks) {
          final bucket = classifyDateBucket(task, now);
          buckets[bucket]?.add(task);
        }
        for (final entry in buckets.entries) {
          if (entry.value.isEmpty) {
            continue;
          }
          sections.add(
            TaskSection(
              id: 'date:${entry.key.name}',
              tasks: sortTasks(entry.value, config.sortBy),
              dateBucket: entry.key,
            ),
          );
        }

      case TaskGroupBy.list:
        final tasksByList = <String?, List<TaskItem>>{};
        for (final task in activeTasks) {
          tasksByList.putIfAbsent(task.listId, () => <TaskItem>[]).add(task);
        }
        // Order sections by task_lists order first, then uncategorized.
        final seenListIds = <String>{};
        for (final list in lists) {
          final listTasks = tasksByList[list.id];
          if (listTasks != null && listTasks.isNotEmpty) {
            seenListIds.add(list.id);
            sections.add(
              TaskSection(
                id: 'list:${list.id}',
                tasks: sortTasks(listTasks, config.sortBy),
                listId: list.id,
              ),
            );
          }
        }
        final uncategorized = <TaskItem>[
          ...(tasksByList[null] ?? const <TaskItem>[]),
          for (final entry in tasksByList.entries)
            if (entry.key != null && !seenListIds.contains(entry.key))
              ...entry.value,
        ];
        if (uncategorized.isNotEmpty) {
          sections.add(
            TaskSection(
              id: 'list:uncategorized',
              tasks: sortTasks(uncategorized, config.sortBy),
              listId: null,
            ),
          );
        }

      case TaskGroupBy.priority:
        for (final priority in const <EventPriority>[
          EventPriority.high,
          EventPriority.medium,
          EventPriority.low,
        ]) {
          final group = activeTasks
              .where((t) => t.priority == priority)
              .toList();
          if (group.isNotEmpty) {
            sections.add(
              TaskSection(
                id: 'priority:${priority.name}',
                tasks: sortTasks(group, config.sortBy),
                priority: priority,
              ),
            );
          }
        }

      case TaskGroupBy.none:
        if (activeTasks.isNotEmpty) {
          sections.add(
            TaskSection(
              id: 'none:all',
              tasks: sortTasks(activeTasks, config.sortBy),
            ),
          );
        }
    }

    if (completedTasks.isNotEmpty && config.showCompleted) {
      final sortedCompleted = List<TaskItem>.of(completedTasks)
        ..sort((a, b) {
          final aDone = a.completedAt ?? a.updatedAt;
          final bDone = b.completedAt ?? b.updatedAt;
          return bDone.compareTo(aDone);
        });
      sections.add(
        TaskSection(
          id: 'date:completed',
          tasks: sortedCompleted,
          dateBucket: TaskDateBucket.completed,
          isCompletedSection: true,
          defaultCollapsed: true,
        ),
      );
    }

    return sections;
  }

  /// Sorts a list of tasks according to [sortBy] without mutating the input list.
  static List<TaskItem> sortTasks(List<TaskItem> input, TaskSortBy sortBy) {
    final sorted = List<TaskItem>.of(input);
    sorted.sort((a, b) {
      int cmp;
      switch (sortBy) {
        case TaskSortBy.dueDate:
          cmp = _compareNullableDate(a.dueAt, b.dueAt);
          if (cmp == 0) {
            cmp = _priorityRank(b.priority)
                .compareTo(_priorityRank(a.priority));
          }
        case TaskSortBy.priority:
          cmp = _priorityRank(b.priority).compareTo(_priorityRank(a.priority));
          if (cmp == 0) {
            cmp = _compareNullableDate(a.dueAt, b.dueAt);
          }
        case TaskSortBy.createdAt:
          cmp = b.createdAt.compareTo(a.createdAt);
        case TaskSortBy.alphabetical:
          cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case TaskSortBy.manual:
          cmp = a.sortOrder.compareTo(b.sortOrder);
          if (cmp == 0) {
            cmp = a.createdAt.compareTo(b.createdAt);
          }
      }
      if (cmp != 0) {
        return cmp;
      }
      return a.createdAt.compareTo(b.createdAt);
    });
    return sorted;
  }

  static int _priorityRank(EventPriority priority) {
    return switch (priority) {
      EventPriority.high => 3,
      EventPriority.medium => 2,
      EventPriority.low => 1,
    };
  }

  static int _compareNullableDate(DateTime? a, DateTime? b) {
    if (a == null && b == null) {
      return 0;
    }
    if (a == null) {
      return 1;
    }
    if (b == null) {
      return -1;
    }
    return a.compareTo(b);
  }
}
