// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_agenda_use_case.dart';
import 'package:ok_agenda/features/tasks/data/task_repository_impl.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

import '../../calendar/calendar_fakes.dart';

void main() {
  final today = DateTime(2026, 12, 18);
  final tomorrow = DateTime(2026, 12, 19);

  CalendarEvent makeEvent({
    required String id,
    required String title,
    required DateTime startAt,
    required DateTime endAt,
    bool isAllDay = false,
    bool isIgnored = false,
    String calendarId = DatabaseDefaults.defaultCalendarId,
  }) {
    return CalendarEvent(
      id: id,
      calendarId: calendarId,
      title: title,
      startAt: startAt,
      endAt: endAt,
      isAllDay: isAllDay,
      isIgnored: isIgnored,
      timezoneId: 'Europe/Paris',
      updatedAt: DateTime.utc(2026, 12, 18),
    );
  }

  group('MyDayAgendaUseCase.aggregate', () {
    test('separates overdue (today only), all-day, and chronologically sorted timed items', () {
      final overdueTask = TaskItem(
        id: 't-overdue',
        listId: 'list-work',
        title: 'Facture en retard',
        dueAt: DateTime.utc(2026, 12, 16),
        hasDueTime: false,
        priority: EventPriority.high,
        createdAt: DateTime.utc(2026, 12, 10),
        updatedAt: DateTime.utc(2026, 12, 10),
      );
      final completedOldTask = TaskItem(
        id: 't-completed-old',
        title: 'Déjà faite',
        isCompleted: true,
        dueAt: DateTime.utc(2026, 12, 15),
        hasDueTime: false,
        createdAt: DateTime.utc(2026, 12, 10),
        updatedAt: DateTime.utc(2026, 12, 15),
      );
      final workList = TaskList(
        id: 'list-work',
        name: 'Travail',
        colorHex: 0xFFF2542D,
        iconName: 'work',
        createdAt: DateTime.utc(2026, 1, 1),
      );

      final items = <CalendarItem>[
        // Timed event at 14:00
        EventCalendarItem(
          id: 'e-afternoon',
          event: makeEvent(
            id: 'e-afternoon',
            title: 'Point équipe',
            startAt: DateTime(2026, 12, 18, 14, 0).toUtc(),
            endAt: DateTime(2026, 12, 18, 15, 0).toUtc(),
          ),
          startAt: DateTime(2026, 12, 18, 14, 0).toUtc(),
          endAt: DateTime(2026, 12, 18, 15, 0).toUtc(),
          colorHex: 0xFF2F7CF6,
        ),
        // Timed note reminder at 11:00
        NoteReminderCalendarItem(
          id: 'note:n1',
          noteId: 'n1',
          title: 'Appeler le dentiste',
          startAt: DateTime(2026, 12, 18, 11, 0).toUtc(),
          endAt: DateTime(2026, 12, 18, 11, 30).toUtc(),
          isAllDay: false,
          colorHex: 0xFFF59E0B,
          hasReminder: true,
          previewText: 'Confirmer le RDV',
        ),
        // Timed task at 09:00
        TaskCalendarItem(
          id: 'task:t-morning',
          taskId: 't-morning',
          title: 'Préparer la démo',
          startAt: DateTime(2026, 12, 18, 9, 0).toUtc(),
          endAt: DateTime(2026, 12, 18, 9, 30).toUtc(),
          isAllDay: false,
          colorHex: 0xFFF2542D,
          listId: 'list-work',
        ),
        // All-day task
        TaskCalendarItem(
          id: 'task:t-allday',
          taskId: 't-allday',
          title: 'Acheter du pain',
          startAt: DateTime.utc(2026, 12, 18),
          endAt: DateTime.utc(2026, 12, 19),
          isAllDay: true,
          colorHex: 0xFF2F7CF6,
        ),
        // Holiday
        HolidayCalendarItem(
          id: 'hol:1',
          title: 'Fête test',
          startAt: DateTime.utc(2026, 12, 18),
          endAt: DateTime.utc(2026, 12, 19),
          countryCode: 'FR',
        ),
        // Tomorrow event (should NOT appear on today)
        EventCalendarItem(
          id: 'e-tomorrow',
          event: makeEvent(
            id: 'e-tomorrow',
            title: 'Déjeuner demain',
            startAt: DateTime(2026, 12, 19, 12, 30).toUtc(),
            endAt: DateTime(2026, 12, 19, 13, 30).toUtc(),
          ),
          startAt: DateTime(2026, 12, 19, 12, 30).toUtc(),
          endAt: DateTime(2026, 12, 19, 13, 30).toUtc(),
          colorHex: 0xFF2EAD6B,
        ),
      ];

      // Today aggregation
      final todayAgenda = MyDayAgendaUseCase.aggregate(
        targetDate: today,
        today: today,
        calendarItems: items,
        allTasks: <TaskItem>[overdueTask, completedOldTask],
        taskLists: <TaskList>[workList],
      );

      expect(todayAgenda.isToday, isTrue);
      expect(todayAgenda.overdueTasks.map((t) => t.taskId), <String>[
        't-overdue',
      ]);
      expect(todayAgenda.taskListNames['list-work'], 'Travail');
      expect(todayAgenda.allDayItems.map((i) => i.id), <String>[
        'hol:1',
        'task:t-allday',
      ]);
      expect(todayAgenda.timedItems.map((i) => i.id), <String>[
        'task:t-morning',
        'note:n1',
        'e-afternoon',
      ]);

      // Tomorrow aggregation: NO overdue section, only tomorrow event
      final tomorrowAgenda = MyDayAgendaUseCase.aggregate(
        targetDate: tomorrow,
        today: today,
        calendarItems: items,
        allTasks: <TaskItem>[overdueTask],
        taskLists: <TaskList>[workList],
      );

      expect(tomorrowAgenda.isToday, isFalse);
      expect(tomorrowAgenda.overdueTasks, isEmpty);
      expect(tomorrowAgenda.allDayItems, isEmpty);
      expect(tomorrowAgenda.timedItems.map((i) => i.id), <String>[
        'e-tomorrow',
      ]);
    });

    test('strictly respects CalendarItemsFilter flags', () {
      final overdueTask = TaskItem(
        id: 't-overdue',
        title: 'En retard',
        dueAt: DateTime.utc(2026, 12, 17),
        hasDueTime: false,
        createdAt: DateTime.utc(2026, 12, 10),
        updatedAt: DateTime.utc(2026, 12, 10),
      );
      final ignoredEvent = EventCalendarItem(
        id: 'e-ignored',
        event: makeEvent(
          id: 'e-ignored',
          title: 'Réunion ignorée',
          startAt: DateTime(2026, 12, 18, 10, 0).toUtc(),
          endAt: DateTime(2026, 12, 18, 11, 0).toUtc(),
          isIgnored: true,
        ),
        startAt: DateTime(2026, 12, 18, 10, 0).toUtc(),
        endAt: DateTime(2026, 12, 18, 11, 0).toUtc(),
        colorHex: 0xFF2F7CF6,
      );
      final noteItem = NoteReminderCalendarItem(
        id: 'note:n1',
        noteId: 'n1',
        title: 'Rappel note',
        startAt: DateTime(2026, 12, 18, 12, 0).toUtc(),
        endAt: DateTime(2026, 12, 18, 12, 30).toUtc(),
        isAllDay: false,
        colorHex: 0xFFF59E0B,
        hasReminder: true,
      );
      final taskItem = TaskCalendarItem(
        id: 'task:t1',
        taskId: 't1',
        title: 'Tâche du jour',
        startAt: DateTime(2026, 12, 18, 13, 0).toUtc(),
        endAt: DateTime(2026, 12, 18, 13, 30).toUtc(),
        isAllDay: false,
        colorHex: 0xFF2F7CF6,
      );

      final filtered = MyDayAgendaUseCase.aggregate(
        targetDate: today,
        today: today,
        calendarItems: <CalendarItem>[ignoredEvent, noteItem, taskItem],
        allTasks: <TaskItem>[overdueTask],
        filter: const CalendarItemsFilter(
          showIgnoredEvents: false,
          showTasks: false,
          showNotes: false,
        ),
      );

      expect(filtered.isEmpty, isTrue);
    });
  });

  group(
    'MyDayAgendaUseCase — Drift integration & postponeAllOverdueToToday',
    () {
      test('postpones overdue date-only and timed tasks to today preserving local time', () async {
        final clock = FixedClock(DateTime(2026, 12, 18, 9, 0));
        final db = AppDatabase.memory(
          seedDefaultTaskLists: false,
          clock: clock,
        );
        addTearDown(db.close);

        final rruleEngine = RruleEngine();
        final calendarRepo = CalendarRepositoryImpl(
          calendarDao: db.calendarDao,
          taskDao: db.taskDao,
          noteDao: db.noteDao,
          nativeCalendarGateway: FakeNativeCalendarGateway(),
          contactsGateway: FakeContactsGateway(),
          rruleEngine: rruleEngine,
          holidayService: HolidayService(),
          clock: clock,
        );
        final taskRepo = TaskRepositoryImpl(
          taskDao: db.taskDao,
          rruleEngine: rruleEngine,
          clock: clock,
          calendarRepository: calendarRepo,
        );
        final useCase = MyDayAgendaUseCase(
          calendarRepository: calendarRepo,
          taskRepository: taskRepo,
          clock: clock,
        );

        await taskRepo.saveTask(
          TaskItem(
            id: 'overdue-all-day',
            title: 'Tâche sans heure',
            dueAt: DateTime.utc(2026, 12, 16),
            hasDueTime: false,
            createdAt: DateTime.utc(2026, 12, 10),
            updatedAt: DateTime.utc(2026, 12, 10),
          ),
        );
        await taskRepo.saveTask(
          TaskItem(
            id: 'overdue-timed',
            title: 'Tâche à 15h30',
            dueAt: DateTime(2026, 12, 17, 15, 30).toUtc(),
            hasDueTime: true,
            createdAt: DateTime.utc(2026, 12, 10),
            updatedAt: DateTime.utc(2026, 12, 10),
          ),
        );

        final before = await useCase.watchForDay(today).first;
        expect(before.overdueTasks, hasLength(2));

        final moved = await useCase.postponeAllOverdueToToday(
          before.overdueTasks,
        );
        expect(moved, 2);

        final after = await useCase.watchForDay(today).first;
        expect(after.overdueTasks, isEmpty);
        expect(
          after.allDayItems.whereType<TaskCalendarItem>().map((t) => t.taskId),
          contains('overdue-all-day'),
        );
        final timedMoved = after.timedItems
            .whereType<TaskCalendarItem>()
            .singleWhere((t) => t.taskId == 'overdue-timed');
        expect(timedMoved.startAt.toLocal().year, 2026);
        expect(timedMoved.startAt.toLocal().month, 12);
        expect(timedMoved.startAt.toLocal().day, 18);
        expect(timedMoved.startAt.toLocal().hour, 15);
        expect(timedMoved.startAt.toLocal().minute, 30);
      });
    },
  );
}
