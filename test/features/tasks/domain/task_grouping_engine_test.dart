// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

TaskItem _task({
  required String id,
  required String title,
  String? listId,
  DateTime? dueAt,
  bool hasDueTime = false,
  bool isCompleted = false,
  DateTime? completedAt,
  EventPriority priority = EventPriority.medium,
  int sortOrder = 0,
  DateTime? createdAt,
}) {
  final ts = createdAt ?? DateTime.utc(2026, 12, 18, 8, 0);
  return TaskItem(
    id: id,
    listId: listId,
    title: title,
    dueAt: dueAt,
    hasDueTime: hasDueTime,
    isCompleted: isCompleted,
    completedAt: completedAt,
    priority: priority,
    sortOrder: sortOrder,
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  final now = DateTime(2026, 12, 18, 10, 0); // Local 2026-12-18 10:00
  final lists = <TaskList>[
    TaskList(
      id: 'list-personal',
      name: 'Personnel',
      colorHex: 0xFF2F7CF6,
      iconName: 'person',
      sortOrder: 0,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
    TaskList(
      id: 'list-work',
      name: 'Travail',
      colorHex: 0xFF7E7DF0,
      iconName: 'work',
      sortOrder: 1,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  group('TaskGroupingEngine — date bucketing & counts', () {
    test('groups into exact buckets: Overdue, Today, Tomorrow, Upcoming, No date, Completed', () {
      final tasks = <TaskItem>[
        _task(
          id: 't-overdue-day',
          title: 'Overdue yesterday',
          dueAt: DateTime.utc(2026, 12, 17),
        ),
        _task(
          id: 't-overdue-time',
          title: 'Overdue earlier today',
          dueAt: DateTime(2026, 12, 18, 8, 30).toUtc(),
          hasDueTime: true,
        ),
        _task(
          id: 't-today',
          title: 'Today task',
          dueAt: DateTime.utc(2026, 12, 18),
          listId: 'list-work',
        ),
        _task(
          id: 't-tomorrow',
          title: 'Tomorrow task',
          dueAt: DateTime.utc(2026, 12, 19),
          listId: 'list-personal',
        ),
        _task(
          id: 't-upcoming',
          title: 'Next week',
          dueAt: DateTime.utc(2026, 12, 25),
        ),
        _task(id: 't-nodate', title: 'No date task'),
        _task(
          id: 't-done',
          title: 'Finished',
          dueAt: DateTime.utc(2026, 12, 18),
          isCompleted: true,
          completedAt: DateTime.utc(2026, 12, 18, 9, 0),
        ),
      ];

      final sections = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(),
        now: now,
      );

      expect(sections.map((s) => s.dateBucket).toList(), <TaskDateBucket>[
        TaskDateBucket.overdue,
        TaskDateBucket.today,
        TaskDateBucket.tomorrow,
        TaskDateBucket.upcoming,
        TaskDateBucket.noDate,
        TaskDateBucket.completed,
      ]);
      expect(sections[0].tasks.map((t) => t.id), <String>[
        't-overdue-day',
        't-overdue-time',
      ]);
      expect(sections[1].tasks.map((t) => t.id), <String>['t-today']);
      expect(sections[2].tasks.map((t) => t.id), <String>['t-tomorrow']);
      expect(sections[3].tasks.map((t) => t.id), <String>['t-upcoming']);
      expect(sections[4].tasks.map((t) => t.id), <String>['t-nodate']);
      expect(sections[5].isCompletedSection, isTrue);
      expect(sections[5].defaultCollapsed, isTrue);

      final counts = TaskGroupingEngine.computeCounts(tasks, now);
      expect(counts.allActive, 6);
      expect(counts.today, 3); // 2 overdue + 1 today
      expect(counts.scheduled, 5);
      expect(counts.completed, 1);
      expect(counts.byListId['list-work'], 1);
      expect(counts.byListId['list-personal'], 1);
    });

    test('omits overdue section when no task is overdue and hides completed when disabled', () {
      final tasks = <TaskItem>[
        _task(id: 't-today', title: 'Today', dueAt: DateTime.utc(2026, 12, 18)),
        _task(id: 't-done', title: 'Done', isCompleted: true),
      ];

      final sections = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(showCompleted: false),
        now: now,
      );

      expect(sections.length, 1);
      expect(sections.single.dateBucket, TaskDateBucket.today);
    });
  });

  group('TaskGroupingEngine — grouping, sorting & filters', () {
    test('supports grouping by list (with uncategorized) and by priority', () {
      final tasks = <TaskItem>[
        _task(
          id: 'a',
          title: 'A',
          listId: 'list-work',
          priority: EventPriority.low,
        ),
        _task(
          id: 'b',
          title: 'B',
          listId: 'list-personal',
          priority: EventPriority.high,
        ),
        _task(id: 'c', title: 'C', priority: EventPriority.medium),
      ];

      final byList = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(groupBy: TaskGroupBy.list),
        now: now,
      );
      expect(byList.map((s) => s.id), <String>[
        'list:list-personal',
        'list:list-work',
        'list:uncategorized',
      ]);

      final byPriority = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(groupBy: TaskGroupBy.priority),
        now: now,
      );
      expect(byPriority.map((s) => s.priority), <EventPriority>[
        EventPriority.high,
        EventPriority.medium,
        EventPriority.low,
      ]);
    });

    test('sorts by dueDate, priority, createdAt, alphabetical, and manual', () {
      final tasks = <TaskItem>[
        _task(
          id: 't1',
          title: 'Zebra',
          dueAt: DateTime.utc(2026, 12, 20),
          priority: EventPriority.low,
          sortOrder: 2,
          createdAt: DateTime.utc(2026, 12, 18, 7, 0),
        ),
        _task(
          id: 't2',
          title: 'Alpha',
          dueAt: DateTime.utc(2026, 12, 19),
          priority: EventPriority.high,
          sortOrder: 0,
          createdAt: DateTime.utc(2026, 12, 18, 9, 0),
        ),
        _task(
          id: 't3',
          title: 'Mango',
          priority: EventPriority.medium,
          sortOrder: 1,
          createdAt: DateTime.utc(2026, 12, 18, 8, 0),
        ),
      ];

      expect(
        TaskGroupingEngine.sortTasks(
          tasks,
          TaskSortBy.dueDate,
        ).map((t) => t.id),
        <String>['t2', 't1', 't3'],
      );
      expect(
        TaskGroupingEngine.sortTasks(
          tasks,
          TaskSortBy.priority,
        ).map((t) => t.id),
        <String>['t2', 't3', 't1'],
      );
      expect(
        TaskGroupingEngine.sortTasks(
          tasks,
          TaskSortBy.createdAt,
        ).map((t) => t.id),
        <String>['t2', 't3', 't1'],
      );
      expect(
        TaskGroupingEngine.sortTasks(
          tasks,
          TaskSortBy.alphabetical,
        ).map((t) => t.id),
        <String>['t2', 't3', 't1'],
      );
      expect(
        TaskGroupingEngine.sortTasks(tasks, TaskSortBy.manual).map((t) => t.id),
        <String>['t2', 't3', 't1'],
      );
    });

    test(
      'applies smart views, priority filter, and due-date filter accurately',
      () {
        final tasks = <TaskItem>[
          _task(
            id: 't-high-due',
            title: 'High due',
            dueAt: DateTime.utc(2026, 12, 18),
            priority: EventPriority.high,
          ),
          _task(
            id: 't-high-nodue',
            title: 'High no due',
            priority: EventPriority.high,
          ),
          _task(
            id: 't-low-due',
            title: 'Low due',
            dueAt: DateTime.utc(2026, 12, 22),
            priority: EventPriority.low,
          ),
        ];

        final highWithDate = TaskGroupingEngine.buildSections(
          allTasks: tasks,
          lists: lists,
          config: const TaskFilterConfig(
            priorityFilter: EventPriority.high,
            dueFilter: TaskDueFilter.withDueDate,
            groupBy: TaskGroupBy.none,
          ),
          now: now,
        );
        expect(highWithDate.single.tasks.map((t) => t.id), <String>[
          't-high-due',
        ]);

        final scheduled = TaskGroupingEngine.buildSections(
          allTasks: tasks,
          lists: lists,
          config: const TaskFilterConfig(
            smartView: TaskSmartView.scheduled,
            groupBy: TaskGroupBy.none,
          ),
          now: now,
        );
        expect(scheduled.single.tasks.map((t) => t.id), <String>[
          't-high-due',
          't-low-due',
        ]);

        final withoutDate = TaskGroupingEngine.buildSections(
          allTasks: tasks,
          lists: lists,
          config: const TaskFilterConfig(
            dueFilter: TaskDueFilter.withoutDueDate,
            groupBy: TaskGroupBy.none,
          ),
          now: now,
        );
        expect(withoutDate.single.tasks.map((t) => t.id), <String>[
          't-high-nodue',
        ]);
      },
    );

    test('scopes Today, Completed, and Custom list views accurately', () {
      final tasks = <TaskItem>[
        _task(
          id: 't-overdue',
          title: 'Overdue',
          listId: 'list-work',
          dueAt: DateTime.utc(2026, 12, 17),
        ),
        _task(
          id: 't-today',
          title: 'Today',
          listId: 'list-work',
          dueAt: DateTime.utc(2026, 12, 18),
        ),
        _task(
          id: 't-future',
          title: 'Future',
          listId: 'list-work',
          dueAt: DateTime.utc(2026, 12, 24),
        ),
        _task(
          id: 't-done',
          title: 'Done',
          listId: 'list-work',
          isCompleted: true,
          completedAt: DateTime.utc(2026, 12, 18, 9, 0),
        ),
      ];

      final todaySections = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(smartView: TaskSmartView.today),
        now: now,
      );
      expect(todaySections.map((s) => s.dateBucket), <TaskDateBucket>[
        TaskDateBucket.overdue,
        TaskDateBucket.today,
      ]);

      final completedSections = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(smartView: TaskSmartView.completed),
        now: now,
      );
      expect(completedSections.length, 1);
      expect(completedSections.single.defaultCollapsed, isFalse);
      expect(completedSections.single.tasks.map((t) => t.id), <String>[
        't-done',
      ]);

      final workHiddenCompleted = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(
          selectedListId: 'list-work',
          showCompleted: false,
          groupBy: TaskGroupBy.none,
        ),
        now: now,
      );
      expect(workHiddenCompleted.single.tasks.map((t) => t.id), <String>[
        't-overdue',
        't-today',
        't-future',
      ]);
    });

    test('scopes Today, Completed, and Custom list views accurately', () {
      final tasks = <TaskItem>[
        _task(
          id: 't-overdue',
          title: 'Overdue',
          listId: 'list-work',
          dueAt: DateTime.utc(2026, 12, 17),
        ),
        _task(
          id: 't-today',
          title: 'Today',
          listId: 'list-work',
          dueAt: DateTime.utc(2026, 12, 18),
        ),
        _task(
          id: 't-future',
          title: 'Future',
          listId: 'list-work',
          dueAt: DateTime.utc(2026, 12, 24),
        ),
        _task(
          id: 't-done',
          title: 'Done',
          listId: 'list-work',
          isCompleted: true,
          completedAt: DateTime.utc(2026, 12, 18, 9, 0),
        ),
      ];

      final todaySections = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(smartView: TaskSmartView.today),
        now: now,
      );
      expect(todaySections.map((s) => s.dateBucket), <TaskDateBucket>[
        TaskDateBucket.overdue,
        TaskDateBucket.today,
      ]);

      final completedSections = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(smartView: TaskSmartView.completed),
        now: now,
      );
      expect(completedSections.length, 1);
      expect(completedSections.single.defaultCollapsed, isFalse);
      expect(completedSections.single.tasks.map((t) => t.id), <String>[
        't-done',
      ]);

      final workHiddenCompleted = TaskGroupingEngine.buildSections(
        allTasks: tasks,
        lists: lists,
        config: const TaskFilterConfig(
          selectedListId: 'list-work',
          showCompleted: false,
          groupBy: TaskGroupBy.none,
        ),
        now: now,
      );
      expect(workHiddenCompleted.single.tasks.map((t) => t.id), <String>[
        't-overdue',
        't-today',
        't-future',
      ]);
    });
  });
}
