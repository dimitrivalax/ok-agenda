// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';

import '../../features/calendar/calendar_fakes.dart';

void main() {
  late FixedClock clock;
  late FakeNotificationPlatformAdapter adapter;
  late FixedDeviceTimezoneProvider timezoneProvider;
  late LocalNotificationService service;

  setUp(() {
    // 2026-12-18 08:30 UTC (= 09:30 Europe/Paris).
    clock = FixedClock(DateTime.utc(2026, 12, 18, 8, 30));
    adapter = FakeNotificationPlatformAdapter();
    timezoneProvider = FixedDeviceTimezoneProvider('Europe/Paris');
    service = LocalNotificationService(
      adapter: adapter,
      clock: clock,
      deviceTimezoneProvider: timezoneProvider,
    );
  });

  tearDown(() async {
    await service.dispose();
  });

  group('NotificationPayload serialization & GoRouter routing', () {
    test('serializes, parses, and maps event/task/note payloads to routes', () {
      const eventPayload = NotificationPayload(
        type: NotificationTargetType.event,
        id: 'evt-123',
      );
      expect(eventPayload.toJsonString(), '{"type":"event","id":"evt-123"}');
      expect(
        NotificationPayload.tryParse(eventPayload.toJsonString()),
        eventPayload,
      );
      expect(eventPayload.toRoutePath(), '/calendar/event/evt-123');

      const taskPayload = NotificationPayload(
        type: NotificationTargetType.task,
        id: 'tsk-456',
      );
      expect(taskPayload.toRoutePath(), '/tasks/tsk-456');

      const notePayload = NotificationPayload(
        type: NotificationTargetType.note,
        id: 'nte-789',
      );
      expect(notePayload.toRoutePath(), '/notes/nte-789');
    });

    test(
      'defensively rejects malformed payloads and emits taps on stream',
      () async {
        expect(NotificationPayload.tryParse(null), isNull);
        expect(NotificationPayload.tryParse('not json'), isNull);
        expect(
          NotificationPayload.tryParse('{"type":"unknown","id":"1"}'),
          isNull,
        );
        expect(
          NotificationPayload.tryParse('{"type":"event","id":""}'),
          isNull,
        );

        await service.initialize();
        expect(adapter.initialized, isTrue);

        final received = <NotificationPayload>[];
        final sub = service.onNotificationTapped.listen(received.add);
        addTearDown(sub.cancel);

        const tapped = NotificationPayload(
          type: NotificationTargetType.note,
          id: 'note-42',
        );
        adapter.simulateTap(tapped);
        await Future<void>.delayed(Duration.zero);
        expect(received, <NotificationPayload>[tapped]);
      },
    );
  });

  group('Trigger time calculations', () {
    test('computes timed event reminder X minutes before start', () {
      final trigger = service.computeEventReminderTriggerAt(
        occurrenceStartAt: DateTime.utc(2026, 12, 18, 14, 0),
        isAllDay: false,
        minutesBefore: 15,
        timezoneId: 'Europe/Paris',
      );
      expect(trigger, DateTime.utc(2026, 12, 18, 13, 45));
    });

    test('computes all-day reminder at 09:00 local time (540 min) and 1 day before', () {
      // 2026-12-25 in Europe/Paris (UTC+1) -> 09:00 CET = 08:00 UTC.
      final sameDay = service.computeEventReminderTriggerAt(
        occurrenceStartAt: DateTime.utc(2026, 12, 25),
        isAllDay: true,
        minutesBefore: 0,
        timezoneId: 'Europe/Paris',
      );
      expect(sameDay, DateTime.utc(2026, 12, 25, 8, 0));

      // 1 day before (1440 min) -> 2026-12-24 09:00 CET = 08:00 UTC.
      final dayBefore = service.computeEventReminderTriggerAt(
        occurrenceStartAt: DateTime.utc(2026, 12, 25),
        isAllDay: true,
        minutesBefore: 1440,
        timezoneId: 'Europe/Paris',
      );
      expect(dayBefore, DateTime.utc(2026, 12, 24, 8, 0));
    });
  });

  group('Sliding window ≤ 60, non-duplication native & channels', () {
    test(
      'strictly caps scheduled notifications at 60 earliest upcoming items',
      () async {
        final localCalendar = CalendarAccount(
          id: DatabaseDefaults.defaultCalendarId,
          name: 'Mon agenda',
          colorHex: DatabaseDefaults.defaultCalendarColorHex,
          createdAt: clock.now(),
        );

        // Daily recurring event for 90 days -> 90 future candidate reminders.
        final dailyEvent = CalendarEvent(
          id: 'evt-daily',
          calendarId: localCalendar.id,
          title: 'Pilule quotidienne',
          startAt: DateTime.utc(2026, 12, 19, 10, 0),
          endAt: DateTime.utc(2026, 12, 19, 10, 15),
          timezoneId: 'UTC',
          rrule: 'FREQ=DAILY;COUNT=90',
          reminders: const <EventReminder>[
            EventReminder(
              id: 'r-1',
              eventId: 'evt-daily',
              minutesBefore: 10,
              notificationId: 100,
            ),
          ],
          updatedAt: clock.now(),
        );

        // Plus an urgent task firing sooner than the first event occurrence.
        final urgentTask = TaskReminderSource(
          taskId: 'task-urgent',
          title: 'Appeler banque',
          reminderAt: DateTime.utc(2026, 12, 18, 9, 0),
          notificationId: 5001,
        );

        final scheduled = await service.rescheduleFromSources(
          notificationsEnabled: true,
          calendars: <CalendarAccount>[localCalendar],
          events: <CalendarEvent>[dailyEvent],
          tasks: <TaskReminderSource>[urgentTask],
        );

        expect(
          scheduled,
          hasLength(LocalNotificationService.maxScheduledNotifications),
        );
        expect(scheduled.length, lessThanOrEqualTo(60));
        expect(adapter.scheduled, hasLength(60));

        // Earliest notification must be the urgent task on tasks channel.
        expect(scheduled.first.id, 5001);
        expect(scheduled.first.channel, NotificationChannelType.tasks);
        expect(scheduled.first.payload.toRoutePath(), '/tasks/task-urgent');

        // Verify chronological order across all 60 scheduled notifications.
        for (var i = 1; i < scheduled.length; i++) {
          expect(
            scheduled[i].scheduledAt.isBefore(scheduled[i - 1].scheduledAt),
            isFalse,
          );
        }
      },
    );

    test('never duplicates reminders for native OS calendar events while scheduling local events, birthdays, tasks, and notes', () async {
      final localCal = CalendarAccount(
        id: DatabaseDefaults.defaultCalendarId,
        name: 'Mon agenda',
        colorHex: DatabaseDefaults.defaultCalendarColorHex,
        createdAt: clock.now(),
      );
      final nativeCal = CalendarAccount(
        id: CalendarAccount.buildNativeLocalId('google-1'),
        name: 'Google',
        colorHex: 0xFF1A73E8,
        sourceType: CalendarSourceType.native,
        nativeCalendarId: 'google-1',
        createdAt: clock.now(),
      );

      final localEvent = CalendarEvent(
        id: 'local-e1',
        calendarId: localCal.id,
        title: 'RDV Local',
        emoji: '📅',
        startAt: DateTime.utc(2026, 12, 18, 12, 0),
        endAt: DateTime.utc(2026, 12, 18, 13, 0),
        timezoneId: 'Europe/Paris',
        reminders: const <EventReminder>[
          EventReminder(
            id: 'r-local',
            eventId: 'local-e1',
            minutesBefore: 10,
            notificationId: 101,
          ),
        ],
        updatedAt: clock.now(),
      );

      final nativeEvent = CalendarEvent(
        id: 'native-e1',
        calendarId: nativeCal.id,
        nativeEventId: 'os-evt-99',
        title: 'Réunion Google',
        startAt: DateTime.utc(2026, 12, 18, 13, 0),
        endAt: DateTime.utc(2026, 12, 18, 14, 0),
        timezoneId: 'Europe/Paris',
        reminders: const <EventReminder>[
          EventReminder(
            id: 'r-native',
            eventId: 'native-e1',
            minutesBefore: 10,
            notificationId: 202,
          ),
        ],
        updatedAt: clock.now(),
      );

      final scheduled = await service.rescheduleFromSources(
        notificationsEnabled: true,
        calendars: <CalendarAccount>[localCal, nativeCal],
        events: <CalendarEvent>[localEvent, nativeEvent],
        birthdays: const <ContactBirthday>[
          ContactBirthday(
            contactId: 'c-1',
            displayName: 'Claire',
            month: 12,
            day: 20,
            birthYear: 1990,
          ),
        ],
        tasks: <TaskReminderSource>[
          TaskReminderSource(
            taskId: 't-1',
            title: 'Payer loyer',
            reminderAt: DateTime.utc(2026, 12, 18, 15, 0),
            notificationId: 303,
          ),
          TaskReminderSource(
            taskId: 't-done',
            title: 'Déjà faite',
            reminderAt: DateTime.utc(2026, 12, 18, 16, 0),
            notificationId: 304,
            isCompleted: true,
          ),
        ],
        notes: <NoteReminderSource>[
          NoteReminderSource(
            noteId: 'n-1',
            title: 'Liste valise',
            reminderAt: DateTime.utc(2026, 12, 18, 17, 0),
            notificationId: 404,
          ),
        ],
      );

      expect(scheduled, hasLength(4));
      // Native event must NOT be present!
      expect(scheduled.any((s) => s.payload.id == 'native-e1'), isFalse);

      // Verify channels for each entity type.
      final byId = <int, ScheduledNotificationRequest>{
        for (final item in scheduled) item.id: item,
      };
      expect(byId[101]?.channel, NotificationChannelType.events);
      expect(byId[101]?.channel.channelId, 'ok_agenda_events');
      expect(byId[101]?.title, '📅 RDV Local');

      expect(byId[303]?.channel, NotificationChannelType.tasks);
      expect(byId[303]?.channel.channelId, 'ok_agenda_tasks');

      expect(byId[404]?.channel, NotificationChannelType.notes);
      expect(byId[404]?.channel.channelId, 'ok_agenda_notes');

      final birthdayNotif = scheduled.singleWhere(
        (s) => s.title.contains('Claire'),
      );
      expect(birthdayNotif.channel, NotificationChannelType.events);
      expect(birthdayNotif.scheduledAt, DateTime.utc(2026, 12, 20, 8, 0));
    });

    test(
      'cancels pending notifications on deletion and when disabled',
      () async {
        await adapter.schedule(
          ScheduledNotificationRequest(
            id: 777,
            channel: NotificationChannelType.events,
            title: 'Test',
            body: '',
            scheduledAt: DateTime.utc(2026, 12, 19, 10, 0),
            timezoneId: 'UTC',
            payload: const NotificationPayload(
              type: NotificationTargetType.event,
              id: 'e-777',
            ),
          ),
        );
        expect(await service.getPendingNotificationIds(), <int>[777]);

        await service.cancelNotification(777);
        expect(await service.getPendingNotificationIds(), isEmpty);
        expect(adapter.canceledIds, contains(777));

        final disabledResult = await service.rescheduleFromSources(
          notificationsEnabled: false,
          calendars: const <CalendarAccount>[],
          events: const <CalendarEvent>[],
        );
        expect(disabledResult, isEmpty);
        expect(adapter.cancelAllCount, 1);
      },
    );

    test(
      'rescheduleFromDatabase loads Drift events, tasks, and notes',
      () async {
        final db = AppDatabase.memory(clock: clock);
        addTearDown(db.close);

        await db.calendarDao.upsertEvent(
          EventsCompanion.insert(
            id: 'db-evt-1',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Concert',
            startAt: DateTime.utc(2026, 12, 19, 20, 0).millisecondsSinceEpoch,
            endAt: DateTime.utc(2026, 12, 19, 22, 0).millisecondsSinceEpoch,
            timezoneId: 'Europe/Paris',
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );
        await db.calendarDao.upsertReminder(
          RemindersCompanion.insert(
            id: 'db-rem-1',
            eventId: 'db-evt-1',
            minutesBefore: 30,
            notificationId: 8001,
          ),
        );
        await db.taskDao.upsertTask(
          TasksCompanion.insert(
            id: 'db-task-1',
            title: 'Acheter billets',
            reminderAt: Value(
              DateTime.utc(2026, 12, 19, 10, 0).millisecondsSinceEpoch,
            ),
            notificationId: const Value(8002),
            createdAt: clock.now().millisecondsSinceEpoch,
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'db-note-1',
            title: 'Adresse salle',
            contentJson: '[]',
            plainText: '12 rue de la Paix',
            reminderAt: Value(
              DateTime.utc(2026, 12, 19, 18, 0).millisecondsSinceEpoch,
            ),
            notificationId: const Value(8003),
            createdAt: clock.now().millisecondsSinceEpoch,
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );

        final scheduled = await service.rescheduleFromDatabase(
          calendarDao: db.calendarDao,
          taskDao: db.taskDao,
          noteDao: db.noteDao,
          notificationsEnabled: true,
        );

        expect(scheduled.map((s) => s.id).toList(), <int>[8002, 8003, 8001]);
        expect(scheduled[0].channel, NotificationChannelType.tasks);
        expect(scheduled[1].channel, NotificationChannelType.notes);
        expect(scheduled[2].channel, NotificationChannelType.events);
        expect(scheduled[2].scheduledAt, DateTime.utc(2026, 12, 19, 19, 30));
      },
    );

    test('expands recurring note reminders on ok_agenda_notes and skips archived notes', () async {
      final scheduled = await service.rescheduleFromSources(
        notificationsEnabled: true,
        calendars: const <CalendarAccount>[],
        events: const <CalendarEvent>[],
        notes: <NoteReminderSource>[
          NoteReminderSource(
            noteId: 'note-weekly',
            title: 'Revue hebdo',
            body: 'Préparer ordre du jour',
            reminderAt: DateTime.utc(2026, 12, 19, 9, 0),
            reminderRrule: 'FREQ=WEEKLY;COUNT=4',
          ),
          NoteReminderSource(
            noteId: 'note-archived',
            title: 'Archivée',
            body: 'Ne doit pas sonner',
            reminderAt: DateTime.utc(2026, 12, 19, 10, 0),
            isArchived: true,
          ),
        ],
      );

      expect(scheduled, hasLength(4));
      for (final req in scheduled) {
        expect(req.channel, NotificationChannelType.notes);
        expect(req.channel.channelId, 'ok_agenda_notes');
        expect(req.title, 'Revue hebdo');
        expect(req.body, 'Préparer ordre du jour');
        expect(req.payload.type, NotificationTargetType.note);
        expect(req.payload.toRoutePath(), '/notes/note-weekly');
      }
      expect(scheduled.map((r) => r.scheduledAt).toList(), <DateTime>[
        DateTime.utc(2026, 12, 19, 9, 0),
        DateTime.utc(2026, 12, 26, 9, 0),
        DateTime.utc(2027, 1, 2, 9, 0),
        DateTime.utc(2027, 1, 9, 9, 0),
      ]);
      // Each recurring occurrence has a unique notification ID.
      expect(scheduled.map((r) => r.id).toSet(), hasLength(4));
    });

    test('expands recurring note reminders on ok_agenda_notes and skips archived notes', () async {
      final scheduled = await service.rescheduleFromSources(
        notificationsEnabled: true,
        calendars: const <CalendarAccount>[],
        events: const <CalendarEvent>[],
        notes: <NoteReminderSource>[
          NoteReminderSource(
            noteId: 'note-weekly',
            title: 'Revue hebdo',
            body: 'Préparer ordre du jour',
            reminderAt: DateTime.utc(2026, 12, 19, 9, 0),
            reminderRrule: 'FREQ=WEEKLY;COUNT=4',
          ),
          NoteReminderSource(
            noteId: 'note-archived',
            title: 'Archivée',
            body: 'Ne doit pas sonner',
            reminderAt: DateTime.utc(2026, 12, 19, 10, 0),
            isArchived: true,
          ),
        ],
      );

      expect(scheduled, hasLength(4));
      for (final req in scheduled) {
        expect(req.channel, NotificationChannelType.notes);
        expect(req.channel.channelId, 'ok_agenda_notes');
        expect(req.title, 'Revue hebdo');
        expect(req.body, 'Préparer ordre du jour');
        expect(req.payload.type, NotificationTargetType.note);
        expect(req.payload.toRoutePath(), '/notes/note-weekly');
      }
      expect(scheduled.map((r) => r.scheduledAt).toList(), <DateTime>[
        DateTime.utc(2026, 12, 19, 9, 0),
        DateTime.utc(2026, 12, 26, 9, 0),
        DateTime.utc(2027, 1, 2, 9, 0),
        DateTime.utc(2027, 1, 9, 9, 0),
      ]);
      // Each recurring occurrence has a unique notification ID.
      expect(scheduled.map((r) => r.id).toSet(), hasLength(4));
    });

    test('auto-initializes adapter before rescheduling and surfaces cold-start launch payload', () async {
      expect(adapter.initialized, isFalse);

      const coldLaunch = NotificationPayload(
        type: NotificationTargetType.task,
        id: 'task-cold-start',
      );
      adapter.launchPayload = coldLaunch;

      final payload = await service.getLaunchNotificationPayload();
      expect(adapter.initialized, isTrue);
      expect(payload, coldLaunch);
      // Consumed once.
      expect(await service.getLaunchNotificationPayload(), isNull);
    });

    test(
      'auto-initializes adapter before rescheduling and surfaces cold-start launch payload',
      () async {
        expect(adapter.initialized, isFalse);

        const coldLaunch = NotificationPayload(
          type: NotificationTargetType.task,
          id: 'task-cold-start',
        );
        adapter.launchPayload = coldLaunch;

        final payload = await service.getLaunchNotificationPayload();
        expect(adapter.initialized, isTrue);
        expect(payload, coldLaunch);
        // Consumed once.
        expect(await service.getLaunchNotificationPayload(), isNull);
      },
    );
  });
}
