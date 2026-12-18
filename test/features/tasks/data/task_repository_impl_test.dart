// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/tasks/data/task_repository_impl.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

import '../../calendar/calendar_fakes.dart';

void main() {
  late FixedClock clock;
  late AppDatabase db;
  late CalendarRepositoryImpl calendarRepo;
  late TaskRepositoryImpl taskRepo;
  late List<int> canceledNotifications;
  late int rescheduleCount;

  setUp(() {
    clock = FixedClock(DateTime.utc(2026, 12, 18, 9, 0));
    db = AppDatabase.memory(seedDefaultTaskLists: true, clock: clock);
    canceledNotifications = <int>[];
    rescheduleCount = 0;

    final rruleEngine = RruleEngine();
    calendarRepo = CalendarRepositoryImpl(
      calendarDao: db.calendarDao,
      taskDao: db.taskDao,
      noteDao: db.noteDao,
      nativeCalendarGateway: FakeNativeCalendarGateway(),
      contactsGateway: FakeContactsGateway(),
      rruleEngine: rruleEngine,
      holidayService: HolidayService(),
      clock: clock,
    );
    taskRepo = TaskRepositoryImpl(
      taskDao: db.taskDao,
      rruleEngine: rruleEngine,
      clock: clock,
      calendarRepository: calendarRepo,
      onCancelNotifications: (ids) async => canceledNotifications.addAll(ids),
      onScheduleChanged: () async => rescheduleCount++,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('TaskRepositoryImpl — lists & tasks CRUD', () {
    test(
      'deleting a custom list preserves its tasks as uncategorized by default',
      () async {
        final list = await taskRepo.saveTaskList(
          TaskList(
            id: 'list-custom',
            name: 'Projet',
            colorHex: 0xFFF2542D,
            iconName: 'star',
            sortOrder: 5,
            createdAt: clock.now().toUtc(),
          ),
        );
        await taskRepo.saveTask(
          TaskItem(
            id: 't-in-list',
            listId: list.id,
            title: 'Maquette UI',
            createdAt: clock.now().toUtc(),
            updatedAt: clock.now().toUtc(),
          ),
        );

        await taskRepo.deleteTaskList(list.id, deleteTasks: false);

        final remainingTask = await taskRepo.getTaskById('t-in-list');
        expect(remainingTask, isNotNull);
        expect(remainingTask!.listId, isNull);
      },
    );

    test('schedules notification on save, cancels on delete, and restores full snapshot with subtasks', () async {
      final saved = await taskRepo.saveTask(
        TaskItem(
          id: 't-rem-1',
          title: 'Appeler banque',
          dueAt: DateTime.utc(2026, 12, 18, 14, 0),
          hasDueTime: true,
          reminderAt: DateTime.utc(2026, 12, 18, 13, 45),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
          subtasks: const <SubTask>[
            SubTask(id: 's1', taskId: 't-rem-1', title: 'Préparer RIB'),
          ],
        ),
      );

      expect(saved.notificationId, isNotNull);
      expect(rescheduleCount, greaterThanOrEqualTo(1));

      final deletedSnapshot = await taskRepo.deleteTask(saved.id);
      expect(deletedSnapshot, isNotNull);
      expect(deletedSnapshot!.subtasks.length, 1);
      expect(canceledNotifications, contains(saved.notificationId));
      expect(await taskRepo.getTaskById(saved.id), isNull);

      await taskRepo.restoreTask(deletedSnapshot);
      final restored = await taskRepo.getTaskById(saved.id);
      expect(restored, isNotNull);
      expect(restored!.subtasks.length, 1);
      expect(restored.subtasks.single.title, 'Préparer RIB');
    });

    test('deleteTaskList with deleteTasks=true removes tasks and cancels notifications; notification ID matches LocalNotificationService', () async {
      final list = await taskRepo.saveTaskList(
        TaskList(
          id: 'list-purge',
          name: 'À purger',
          colorHex: 0xFF06B6D4,
          iconName: 'folder',
          sortOrder: 6,
          createdAt: clock.now().toUtc(),
        ),
      );
      final saved = await taskRepo.saveTask(
        TaskItem(
          id: 't-purge-1',
          listId: list.id,
          title: 'Tâche temporaire',
          reminderAt: DateTime.utc(2026, 12, 19, 10, 0),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

      expect(
        saved.notificationId,
        LocalNotificationService.generateNotificationId('task:t-purge-1'),
      );

      await taskRepo.deleteTaskList(list.id, deleteTasks: true);
      expect(await taskRepo.getTaskById(saved.id), isNull);
      expect(canceledNotifications, contains(saved.notificationId));
    });

    test('duplicates a task resetting completion & subtasks and moves between lists', () async {
      await taskRepo.saveTask(
        TaskItem(
          id: 't-dup-src',
          listId: DatabaseDefaults.defaultTaskListPersonalId,
          title: 'Routine matin',
          isCompleted: true,
          completedAt: clock.now().toUtc(),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
          subtasks: const <SubTask>[
            SubTask(
              id: 's-dup-1',
              taskId: 't-dup-src',
              title: 'Étirements',
              isCompleted: true,
            ),
          ],
        ),
      );

      final duplicated = await taskRepo.duplicateTask('t-dup-src');
      expect(duplicated, isNotNull);
      expect(duplicated!.id, isNot('t-dup-src'));
      expect(duplicated.isCompleted, isFalse);
      expect(duplicated.subtasks.single.isCompleted, isFalse);

      await taskRepo.moveTaskToList(
        duplicated.id,
        DatabaseDefaults.defaultTaskListWorkId,
      );
      final moved = await taskRepo.getTaskById(duplicated.id);
      expect(moved!.listId, DatabaseDefaults.defaultTaskListWorkId);
    });

    test('deleteTaskList with deleteTasks=true removes tasks and cancels notifications; notification ID matches LocalNotificationService', () async {
      final list = await taskRepo.saveTaskList(
        TaskList(
          id: 'list-purge',
          name: 'À purger',
          colorHex: 0xFF06B6D4,
          iconName: 'folder',
          sortOrder: 6,
          createdAt: clock.now().toUtc(),
        ),
      );
      final saved = await taskRepo.saveTask(
        TaskItem(
          id: 't-purge-1',
          listId: list.id,
          title: 'Tâche temporaire',
          reminderAt: DateTime.utc(2026, 12, 19, 10, 0),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

      expect(
        saved.notificationId,
        LocalNotificationService.generateNotificationId('task:t-purge-1'),
      );

      await taskRepo.deleteTaskList(list.id, deleteTasks: true);
      expect(await taskRepo.getTaskById(saved.id), isNull);
      expect(canceledNotifications, contains(saved.notificationId));
    });

    test('duplicates a task resetting completion & subtasks and moves between lists', () async {
      await taskRepo.saveTask(
        TaskItem(
          id: 't-dup-src',
          listId: DatabaseDefaults.defaultTaskListPersonalId,
          title: 'Routine matin',
          isCompleted: true,
          completedAt: clock.now().toUtc(),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
          subtasks: const <SubTask>[
            SubTask(
              id: 's-dup-1',
              taskId: 't-dup-src',
              title: 'Étirements',
              isCompleted: true,
            ),
          ],
        ),
      );

      final duplicated = await taskRepo.duplicateTask('t-dup-src');
      expect(duplicated, isNotNull);
      expect(duplicated!.id, isNot('t-dup-src'));
      expect(duplicated.isCompleted, isFalse);
      expect(duplicated.subtasks.single.isCompleted, isFalse);

      await taskRepo.moveTaskToList(
        duplicated.id,
        DatabaseDefaults.defaultTaskListWorkId,
      );
      final moved = await taskRepo.getTaskById(duplicated.id);
      expect(moved!.listId, DatabaseDefaults.defaultTaskListWorkId);
    });
  });

  group('TaskRepositoryImpl — recurring completion & Undo', () {
    test('completing a recurring task spawns next occurrence with reset subtasks and shifted reminder; Undo reverts both', () async {
      final initial = await taskRepo.saveTask(
        TaskItem(
          id: 't-rec-1',
          listId: DatabaseDefaults.defaultTaskListWorkId,
          title: 'Rapport hebdo',
          dueAt: DateTime.utc(2026, 12, 18, 15, 0),
          hasDueTime: true,
          reminderAt: DateTime.utc(2026, 12, 18, 14, 30),
          rrule: 'FREQ=WEEKLY;COUNT=3',
          priority: EventPriority.high,
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
          subtasks: const <SubTask>[
            SubTask(
              id: 'sub-1',
              taskId: 't-rec-1',
              title: 'Collecter métriques',
              isCompleted: true,
            ),
            SubTask(
              id: 'sub-2',
              taskId: 't-rec-1',
              title: 'Envoyer email',
              isCompleted: false,
            ),
          ],
        ),
      );

      final completion = await taskRepo.toggleTaskCompleted(initial.id);
      expect(completion, isNotNull);
      expect(completion!.task.isCompleted, isTrue);
      expect(completion.nextRecurringTask, isNotNull);

      final next = completion.nextRecurringTask!;
      expect(next.id, isNot(initial.id));
      expect(next.isCompleted, isFalse);
      expect(next.dueAt, DateTime.utc(2026, 12, 25, 15, 0));
      expect(next.reminderAt, DateTime.utc(2026, 12, 25, 14, 30));
      expect(next.rrule, 'FREQ=WEEKLY;COUNT=2');
      expect(next.subtasks.length, 2);
      expect(next.subtasks.every((s) => !s.isCompleted), isTrue);

      // Undo reverts original task to incomplete and deletes spawned next occurrence.
      await taskRepo.undoTaskCompletion(completion);
      final reverted = await taskRepo.getTaskById(initial.id);
      expect(reverted!.isCompleted, isFalse);
      expect(await taskRepo.getTaskById(next.id), isNull);
    });

    test(
      'does not spawn a next occurrence when COUNT=1 is exhausted',
      () async {
        final last = await taskRepo.saveTask(
          TaskItem(
            id: 't-rec-last',
            title: 'Dernière séance',
            dueAt: DateTime.utc(2026, 12, 18),
            rrule: 'FREQ=DAILY;COUNT=1',
            createdAt: clock.now().toUtc(),
            updatedAt: clock.now().toUtc(),
          ),
        );

        final result = await taskRepo.toggleTaskCompleted(last.id);
        expect(result!.task.isCompleted, isTrue);
        expect(result.nextRecurringTask, isNull);
      },
    );

    test('advances weekday recurrence from Friday to Monday and stops at UNTIL boundary', () async {
      // 2026-12-18 is a Friday -> next weekday occurrence is Monday 2026-12-21.
      await taskRepo.saveTask(
        TaskItem(
          id: 't-weekdays',
          title: 'Stand-up',
          dueAt: DateTime.utc(2026, 12, 18),
          rrule: 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );
      final weekdayRes = await taskRepo.toggleTaskCompleted('t-weekdays');
      expect(weekdayRes!.nextRecurringTask, isNotNull);
      expect(weekdayRes.nextRecurringTask!.dueAt, DateTime.utc(2026, 12, 21));

      // UNTIL=20261218T235959Z stops spawning after 2026-12-18.
      await taskRepo.saveTask(
        TaskItem(
          id: 't-until-end',
          title: 'Fin de série',
          dueAt: DateTime.utc(2026, 12, 18),
          rrule: 'FREQ=DAILY;UNTIL=20261218T235959Z',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );
      final untilRes = await taskRepo.toggleTaskCompleted('t-until-end');
      expect(untilRes!.task.isCompleted, isTrue);
      expect(untilRes.nextRecurringTask, isNull);
    });

    test('advances weekday recurrence from Friday to Monday and stops at UNTIL boundary', () async {
      // 2026-12-18 is a Friday -> next weekday occurrence is Monday 2026-12-21.
      await taskRepo.saveTask(
        TaskItem(
          id: 't-weekdays',
          title: 'Stand-up',
          dueAt: DateTime.utc(2026, 12, 18),
          rrule: 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );
      final weekdayRes = await taskRepo.toggleTaskCompleted('t-weekdays');
      expect(weekdayRes!.nextRecurringTask, isNotNull);
      expect(weekdayRes.nextRecurringTask!.dueAt, DateTime.utc(2026, 12, 21));

      // UNTIL=20261218T235959Z stops spawning after 2026-12-18.
      await taskRepo.saveTask(
        TaskItem(
          id: 't-until-end',
          title: 'Fin de série',
          dueAt: DateTime.utc(2026, 12, 18),
          rrule: 'FREQ=DAILY;UNTIL=20261218T235959Z',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );
      final untilRes = await taskRepo.toggleTaskCompleted('t-until-end');
      expect(untilRes!.task.isCompleted, isTrue);
      expect(untilRes.nextRecurringTask, isNull);
    });
  });

  group(
    'TaskRepositoryImpl — subtasks, postpone, convert & Calendar projection',
    () {
      test(
        'supports subtask CRUD, progress calculation, and reordering',
        () async {
          await taskRepo.saveTask(
            TaskItem(
              id: 't-sub-parent',
              title: 'Préparer voyage',
              createdAt: clock.now().toUtc(),
              updatedAt: clock.now().toUtc(),
            ),
          );

          final s1 = await taskRepo.addSubtask('t-sub-parent', 'Passeport');
          final s2 = await taskRepo.addSubtask('t-sub-parent', 'Billets');
          final s3 = await taskRepo.addSubtask('t-sub-parent', 'Hôtel');

          await taskRepo.toggleSubtask(s2.id, isCompleted: true);
          await taskRepo.reorderSubtasks('t-sub-parent', <String>[
            s3.id,
            s1.id,
            s2.id,
          ]);

          final loaded = await taskRepo.getTaskById('t-sub-parent');
          expect(loaded!.totalSubtaskCount, 3);
          expect(loaded.completedSubtaskCount, 1);
          expect(loaded.subtasks.map((s) => s.title), <String>[
            'Hôtel',
            'Passeport',
            'Billets',
          ]);

          await taskRepo.updateSubtaskTitle(s3.id, 'Réserver hôtel');
          await taskRepo.deleteSubtask(s1.id);
          final afterDelete = await taskRepo.getTaskById('t-sub-parent');
          expect(afterDelete!.totalSubtaskCount, 2);
          expect(afterDelete.subtasks.first.title, 'Réserver hôtel');
        },
      );

      test('postpones preserving reminder offset, converts to event, and projects into Calendar', () async {
        final task = await taskRepo.saveTask(
          TaskItem(
            id: 't-cal-proj',
            listId: DatabaseDefaults.defaultTaskListWorkId,
            title: 'Livraison sprint',
            description: 'Tag v1.2',
            dueAt: DateTime.utc(2026, 12, 18, 16, 0),
            hasDueTime: true,
            reminderAt: DateTime.utc(2026, 12, 18, 15, 30),
            priority: EventPriority.high,
            createdAt: clock.now().toUtc(),
            updatedAt: clock.now().toUtc(),
          ),
        );

        // Verify projection in CalendarRepository.watchCalendarItems.
        final items = await calendarRepo
            .watchCalendarItems(
              DateTime.utc(2026, 12, 18),
              DateTime.utc(2026, 12, 19),
              filter: const CalendarItemsFilter(showHolidays: false),
            )
            .first;
        final projected = items.whereType<TaskCalendarItem>().toList();
        expect(projected.length, 1);
        expect(projected.single.taskId, task.id);
        expect(
          projected.single.colorHex,
          DatabaseDefaults.defaultTaskListWorkColorHex,
        );
        expect(projected.single.isAllDay, isFalse);

        // Postpone by 1 day preserves 30-min reminder offset.
        await taskRepo.postponeTask(task.id, DateTime.utc(2026, 12, 19, 16, 0));
        final postponed = await taskRepo.getTaskById(task.id);
        expect(postponed!.dueAt, DateTime.utc(2026, 12, 19, 16, 0));
        expect(postponed.reminderAt, DateTime.utc(2026, 12, 19, 15, 30));

        // Convert to calendar event.
        final createdEventId = await taskRepo.convertTaskToEvent(task.id);
        expect(createdEventId, isNotNull);
        final event = await calendarRepo.getEventById(createdEventId!);
        expect(event, isNotNull);
        expect(event!.title, 'Livraison sprint');
        expect(event.description, 'Tag v1.2');
        expect(event.priority, EventPriority.high);
        expect(event.reminders.single.minutesBefore, 30);
      });
    },
  );
}
