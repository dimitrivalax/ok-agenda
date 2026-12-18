// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/domain/task_repository.dart';

/// Aggregated agenda snapshot for a single day in `/my-day` (`06-SPEC-MA-JOURNEE.md` section 2.3).
final class MyDayAgenda {
  const MyDayAgenda({
    required this.date,
    required this.isToday,
    required this.overdueTasks,
    required this.allDayItems,
    required this.timedItems,
    this.taskListNames = const <String, String>{},
  });

  /// Normalized local calendar date `(year, month, day)` represented by this snapshot.
  final DateTime date;

  /// True when [date] matches the current calendar day (enabling the overdue section).
  final bool isToday;

  /// Incomplete tasks whose due date precedes the start of today (`isToday == true` only).
  final List<TaskCalendarItem> overdueTasks;

  /// Holidays, contact birthdays, all-day events, date-only tasks, and date-linked notes.
  final List<CalendarItem> allDayItems;

  /// Chronologically sorted timed events, timed tasks, and timed note reminders.
  final List<CalendarItem> timedItems;

  /// Lookup map from `task_lists.id` to display name for task subtitles.
  final Map<String, String> taskListNames;

  bool get isEmpty =>
      overdueTasks.isEmpty && allDayItems.isEmpty && timedItems.isEmpty;

  int get totalCount =>
      overdueTasks.length + allDayItems.length + timedItems.length;
}

/// Pure domain use case aggregating a day's overdue tasks, all-day section,
/// and chronological timeline (`06-SPEC-MA-JOURNEE.md` section 2.3).
final class MyDayAgendaUseCase {
  MyDayAgendaUseCase({
    required this._calendarRepository,
    required this._taskRepository,
    required this._clock,
    this._timezoneService,
  });

  final CalendarRepository _calendarRepository;
  final TaskRepository _taskRepository;
  final Clock _clock;
  final TimezoneService? _timezoneService;

  /// Streams a reactive [MyDayAgenda] for local calendar day [date].
  Stream<MyDayAgenda> watchForDay(
    DateTime date, {
    CalendarItemsFilter filter = const CalendarItemsFilter(),
    AppSettings? settings,
    String? deviceTimezoneId,
  }) {
    final targetDay = _stripTime(date);
    final today = _stripTime(_clock.now());
    final isToday = targetDay == today;
    final needTasksStream = isToday && filter.showTasks;

    // Pad by +/-1 day in UTC so floating UTC-midnight items and local timed items
    // near midnight are always covered regardless of device UTC offset.
    final rangeStartUtc = DateTime.utc(
      targetDay.year,
      targetDay.month,
      targetDay.day,
    ).subtract(const Duration(days: 1));
    final rangeEndUtc = DateTime.utc(
      targetDay.year,
      targetDay.month,
      targetDay.day,
    ).add(const Duration(days: 2));

    late final StreamController<MyDayAgenda> controller;
    final subscriptions = <StreamSubscription<Object?>>[];

    List<CalendarItem>? latestItems;
    List<TaskItem>? latestTasks = needTasksStream ? null : const <TaskItem>[];
    List<TaskList>? latestTaskLists = filter.showTasks
        ? null
        : const <TaskList>[];

    void emitIfReady() {
      if (controller.isClosed ||
          latestItems == null ||
          latestTasks == null ||
          latestTaskLists == null) {
        return;
      }
      controller.add(
        aggregate(
          targetDate: targetDay,
          today: _stripTime(_clock.now()),
          calendarItems: latestItems!,
          allTasks: latestTasks!,
          taskLists: latestTaskLists!,
          filter: filter,
          settings: settings,
          timezoneService: _timezoneService,
          deviceTimezoneId: deviceTimezoneId,
        ),
      );
    }

    controller = StreamController<MyDayAgenda>(
      onListen: () {
        subscriptions.add(
          _calendarRepository
              .watchCalendarItems(rangeStartUtc, rangeEndUtc, filter: filter)
              .listen((items) {
                latestItems = items;
                emitIfReady();
              }, onError: controller.addError),
        );

        if (filter.showTasks) {
          subscriptions.add(
            _taskRepository.watchTaskLists().listen((lists) {
              latestTaskLists = lists;
              emitIfReady();
            }, onError: controller.addError),
          );
        }

        if (needTasksStream) {
          subscriptions.add(
            _taskRepository.watchAllTasks().listen((tasks) {
              latestTasks = tasks;
              emitIfReady();
            }, onError: controller.addError),
          );
        }
      },
      onCancel: () async {
        for (final sub in subscriptions) {
          await sub.cancel();
        }
        subscriptions.clear();
        await controller.close();
      },
    );

    return controller.stream;
  }

  /// Postpones every overdue task to today, preserving local due time when set.
  Future<int> postponeAllOverdueToToday(
    List<TaskCalendarItem> overdueTasks,
  ) async {
    if (overdueTasks.isEmpty) {
      return 0;
    }
    final now = _clock.now();
    final today = _stripTime(now);
    var count = 0;

    for (final task in overdueTasks) {
      final DateTime newDueAt;
      final bool hasDueTime;
      if (task.isAllDay) {
        newDueAt = DateTime.utc(today.year, today.month, today.day);
        hasDueTime = false;
      } else {
        final localDue = task.startAt.toLocal();
        newDueAt = DateTime(
          today.year,
          today.month,
          today.day,
          localDue.hour,
          localDue.minute,
        ).toUtc();
        hasDueTime = true;
      }
      await _taskRepository.postponeTask(
        task.taskId,
        newDueAt,
        hasDueTime: hasDueTime,
      );
      count++;
    }
    return count;
  }

  /// Pure synchronous aggregation engine combining overdue tasks, all-day items,
  /// and chronological timed items while strictly enforcing [filter].
  static MyDayAgenda aggregate({
    required DateTime targetDate,
    required DateTime today,
    required List<CalendarItem> calendarItems,
    List<TaskItem> allTasks = const <TaskItem>[],
    List<TaskList> taskLists = const <TaskList>[],
    CalendarItemsFilter filter = const CalendarItemsFilter(),
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    final normalizedTarget = _stripTime(targetDate);
    final normalizedToday = _stripTime(today);
    final isToday = normalizedTarget == normalizedToday;

    final taskListNames = <String, String>{
      for (final list in taskLists) list.id: list.name,
    };
    final taskListColors = <String, int>{
      for (final list in taskLists) list.id: list.colorHex,
    };

    // 1. Overdue section (strictly today only, incomplete tasks with due_at < start of today).
    final overdueTasks = <TaskCalendarItem>[];
    final overdueTaskIds = <String>{};
    if (isToday && filter.showTasks) {
      final rawOverdue = <TaskItem>[];
      for (final task in allTasks) {
        if (task.isCompleted || task.dueAt == null) {
          continue;
        }
        final dueDay = TaskGroupingEngine.dueLocalDay(task);
        if (dueDay != null && dueDay.isBefore(normalizedToday)) {
          rawOverdue.add(task);
        }
      }

      rawOverdue.sort((a, b) {
        final dueCmp = a.dueAt!.compareTo(b.dueAt!);
        if (dueCmp != 0) {
          return dueCmp;
        }
        final priorityCmp = _priorityWeight(b.priority)
            .compareTo(_priorityWeight(a.priority));
        if (priorityCmp != 0) {
          return priorityCmp;
        }
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });

      for (final task in rawOverdue) {
        overdueTaskIds.add(task.id);
        final start = task.dueAt!.toUtc();
        final end = task.hasDueTime
            ? start.add(const Duration(minutes: 30))
            : DateTime.utc(
                start.year,
                start.month,
                start.day,
              ).add(const Duration(days: 1));
        overdueTasks.add(
          TaskCalendarItem(
            id: 'task:${task.id}',
            taskId: task.id,
            title: task.title,
            startAt: start,
            endAt: end,
            isAllDay: !task.hasDueTime,
            colorHex:
                (task.listId != null ? taskListColors[task.listId!] : null) ??
                DatabaseDefaults.defaultTaskListPersonalColorHex,
            isCompleted: task.isCompleted,
            priority: task.priority,
            listId: task.listId,
            reminderAt: task.reminderAt,
          ),
        );
      }
    }

    // 2. Partition day items into all-day vs timed, respecting all active filters.
    final allDayItems = <CalendarItem>[];
    final timedItems = <CalendarItem>[];

    for (final item in calendarItems) {
      if (!_matchesFilter(item, filter)) {
        continue;
      }
      if (item is TaskCalendarItem && overdueTaskIds.contains(item.taskId)) {
        continue;
      }
      if (!_occursOnDay(
        item,
        normalizedTarget,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      )) {
        continue;
      }
      if (item.isAllDay) {
        allDayItems.add(item);
      } else {
        timedItems.add(item);
      }
    }

    allDayItems.sort((a, b) {
      final rankCmp = _allDayRank(a).compareTo(_allDayRank(b));
      if (rankCmp != 0) {
        return rankCmp;
      }
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    timedItems.sort((a, b) {
      final aStart = _displayStart(
        a,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final bStart = _displayStart(
        b,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final startCmp = aStart.compareTo(bStart);
      if (startCmp != 0) {
        return startCmp;
      }
      final aEnd = _displayEnd(
        a,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final bEnd = _displayEnd(
        b,
        settings: settings,
        timezoneService: timezoneService,
        deviceTimezoneId: deviceTimezoneId,
      );
      final endCmp = aEnd.compareTo(bEnd);
      if (endCmp != 0) {
        return endCmp;
      }
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    return MyDayAgenda(
      date: normalizedTarget,
      isToday: isToday,
      overdueTasks: List<TaskCalendarItem>.unmodifiable(overdueTasks),
      allDayItems: List<CalendarItem>.unmodifiable(allDayItems),
      timedItems: List<CalendarItem>.unmodifiable(timedItems),
      taskListNames: Map<String, String>.unmodifiable(taskListNames),
    );
  }

  static bool _matchesFilter(CalendarItem item, CalendarItemsFilter filter) {
    return switch (item) {
      EventCalendarItem(:final event) =>
        (filter.showIgnoredEvents || !event.isIgnored) &&
            (filter.visibleCalendarIds == null ||
                filter.visibleCalendarIds!.contains(event.calendarId)),
      TaskCalendarItem() => filter.showTasks,
      NoteReminderCalendarItem() => filter.showNotes,
      HolidayCalendarItem() => filter.showHolidays,
      ContactBirthdayCalendarItem() => filter.showContactBirthdays,
    };
  }

  static int _allDayRank(CalendarItem item) {
    return switch (item) {
      HolidayCalendarItem() => 0,
      ContactBirthdayCalendarItem() => 1,
      EventCalendarItem() => 2,
      TaskCalendarItem() => 3,
      NoteReminderCalendarItem() => 4,
    };
  }

  static int _priorityWeight(EventPriority priority) {
    return switch (priority) {
      EventPriority.high => 3,
      EventPriority.medium => 2,
      EventPriority.low => 1,
    };
  }

  static DateTime _stripTime(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime _displayStart(
    CalendarItem item, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    if (item.isAllDay) {
      final utc = item.startAt.toUtc();
      return DateTime(utc.year, utc.month, utc.day);
    }
    if (settings != null &&
        settings.lockTimezone &&
        settings.lockedTimezoneId != null &&
        timezoneService != null) {
      final tzTime = timezoneService.toDisplayTime(
        item.startAt,
        lockTimezone: true,
        lockedTimezoneId: settings.lockedTimezoneId,
        deviceTimezoneId: deviceTimezoneId ?? 'UTC',
      );
      return DateTime(
        tzTime.year,
        tzTime.month,
        tzTime.day,
        tzTime.hour,
        tzTime.minute,
        tzTime.second,
      );
    }
    return item.startAt.toLocal();
  }

  static DateTime _displayEnd(
    CalendarItem item, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    if (item.isAllDay) {
      final utc = item.endAt.toUtc();
      return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute);
    }
    if (settings != null &&
        settings.lockTimezone &&
        settings.lockedTimezoneId != null &&
        timezoneService != null) {
      final tzTime = timezoneService.toDisplayTime(
        item.endAt,
        lockTimezone: true,
        lockedTimezoneId: settings.lockedTimezoneId,
        deviceTimezoneId: deviceTimezoneId ?? 'UTC',
      );
      return DateTime(
        tzTime.year,
        tzTime.month,
        tzTime.day,
        tzTime.hour,
        tzTime.minute,
        tzTime.second,
      );
    }
    return item.endAt.toLocal();
  }

  static bool _occursOnDay(
    CalendarItem item,
    DateTime normalizedDay, {
    AppSettings? settings,
    TimezoneService? timezoneService,
    String? deviceTimezoneId,
  }) {
    final start = _displayStart(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final end = _displayEnd(
      item,
      settings: settings,
      timezoneService: timezoneService,
      deviceTimezoneId: deviceTimezoneId,
    );
    final startDay = _stripTime(start);
    var endDay = _stripTime(end);
    if (end.hour == 0 &&
        end.minute == 0 &&
        end.second == 0 &&
        endDay.isAfter(startDay)) {
      endDay = DateTime(endDay.year, endDay.month, endDay.day - 1);
    }
    if (endDay.isBefore(startDay)) {
      endDay = startDay;
    }
    return !normalizedDay.isBefore(startDay) && !normalizedDay.isAfter(endDay);
  }
}
