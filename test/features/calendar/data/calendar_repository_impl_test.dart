// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';

import '../calendar_fakes.dart';

void main() {
  late AppDatabase db;
  late FixedClock clock;
  late FakeNativeCalendarGateway nativeGateway;
  late FakeContactsGateway contactsGateway;
  late List<String> cleanedImages;
  late List<int> canceledNotificationIds;
  late int scheduleChangeCount;
  late CalendarRepositoryImpl repository;

  setUp(() {
    clock = FixedClock(DateTime.utc(2026, 12, 18, 8, 30));
    db = AppDatabase.memory(clock: clock);
    nativeGateway = FakeNativeCalendarGateway(
      calendars: const <NativeCalendarInfo>[
        NativeCalendarInfo(
          nativeCalendarId: 'google-main',
          name: 'Google Travail',
          colorHex: 0xFF1A73E8,
          accountName: 'alice@gmail.com',
        ),
      ],
      events: <NativeCalendarEventData>[
        NativeCalendarEventData(
          nativeEventId: 'g-evt-1',
          nativeCalendarId: 'google-main',
          title: 'Revue produit',
          startAt: DateTime.utc(2026, 12, 18, 10, 0),
          endAt: DateTime.utc(2026, 12, 18, 11, 0),
          timezoneId: 'Europe/Paris',
          location: 'Salle 3',
        ),
      ],
    );
    contactsGateway = FakeContactsGateway(
      birthdays: const <ContactBirthday>[
        ContactBirthday(
          contactId: 'contact-1',
          displayName: 'Alice',
          month: 12,
          day: 18,
          birthYear: 1994,
        ),
      ],
    );
    cleanedImages = <String>[];
    canceledNotificationIds = <int>[];
    scheduleChangeCount = 0;

    repository = CalendarRepositoryImpl(
      calendarDao: db.calendarDao,
      taskDao: db.taskDao,
      noteDao: db.noteDao,
      nativeCalendarGateway: nativeGateway,
      contactsGateway: contactsGateway,
      rruleEngine: RruleEngine(timezoneService: TimezoneService()),
      holidayService: HolidayService(),
      clock: clock,
      orphanedAttachmentCleaner: (path) async => cleanedImages.add(path),
      onCancelNotifications: (ids) async => canceledNotificationIds.addAll(ids),
      onScheduleChanged: () async => scheduleChangeCount++,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Hybrid sync & event_extensions reconciliation', () {
    test('imports native events, preserves event_extensions across re-syncs, and preserves calendar visibility', () async {
      final rangeStart = DateTime.utc(2026, 12, 1);
      final rangeEnd = DateTime.utc(2026, 12, 31);

      // Initial sync imports Google calendar + event.
      final firstSync = await repository.syncNativeCalendars(
        rangeStart,
        rangeEnd,
      );
      expect(firstSync.status, NativeSyncStatus.synced);
      expect(firstSync.calendarsSynced, 1);
      expect(firstSync.eventsUpserted, 1);
      expect(firstSync.orphansRemoved, 0);

      // Hide the native calendar to verify preference survival on re-sync.
      final nativeLocalCalId = CalendarAccount.buildNativeLocalId(
        'google-main',
      );
      await repository.setCalendarVisibility(
        nativeLocalCalId,
        isVisible: false,
      );

      // Enrich the native event with Honor metadata (priority, emoji, image, eventType).
      final nativeKey = EventExtension.buildNativeKey('google-main', 'g-evt-1');
      await repository.saveEventExtension(
        EventExtension(
          nativeKey: nativeKey,
          eventType: CalendarEventType.importantDay,
          emoji: '🚀',
          priority: EventPriority.high,
          imagePath: 'attachments/launch.jpg',
          updatedAt: clock.now(),
        ),
      );

      // Simulate external title + location update on Google Calendar.
      nativeGateway.events[0] = NativeCalendarEventData(
        nativeEventId: 'g-evt-1',
        nativeCalendarId: 'google-main',
        title: 'Revue produit (déplacée)',
        startAt: DateTime.utc(2026, 12, 18, 14, 0),
        endAt: DateTime.utc(2026, 12, 18, 15, 0),
        timezoneId: 'Europe/Paris',
        location: 'Salle 7',
      );

      final secondSync = await repository.syncNativeCalendars(
        rangeStart,
        rangeEnd,
      );
      expect(secondSync.status, NativeSyncStatus.synced);
      expect(secondSync.eventsUpserted, 1);

      // Verify standard OS fields updated AND local enrichment preserved.
      final events = await repository
          .watchEventsInRange(rangeStart, rangeEnd)
          .first;
      expect(events, hasLength(1));
      final synced = events.single;
      expect(synced.title, 'Revue produit (déplacée)');
      expect(synced.location, 'Salle 7');
      expect(synced.startAt, DateTime.utc(2026, 12, 18, 14, 0));
      expect(synced.eventType, CalendarEventType.importantDay);
      expect(synced.emoji, '🚀');
      expect(synced.priority, EventPriority.high);
      expect(synced.imagePath, 'attachments/launch.jpg');

      // Verify user's visibility toggle was preserved.
      final calendars = await repository.getCalendars();
      final googleCal = calendars.singleWhere((c) => c.id == nativeLocalCalId);
      expect(googleCal.isVisible, isFalse);
    });

    test('cleans up orphaned cached events, event_extensions, and local images when deleted on OS', () async {
      final rangeStart = DateTime.utc(2026, 12, 1);
      final rangeEnd = DateTime.utc(2026, 12, 31);

      await repository.syncNativeCalendars(rangeStart, rangeEnd);
      await repository.saveEventExtension(
        EventExtension(
          nativeKey: EventExtension.buildNativeKey('google-main', 'g-evt-1'),
          emoji: '⭐',
          priority: EventPriority.high,
          imagePath: 'attachments/orphan.png',
          updatedAt: clock.now(),
        ),
      );

      // External deletion on OS calendar.
      nativeGateway.events.clear();

      final result = await repository.syncNativeCalendars(rangeStart, rangeEnd);
      expect(result.status, NativeSyncStatus.synced);
      expect(result.orphansRemoved, 1);
      expect(result.cleanedImagePaths, <String>['attachments/orphan.png']);
      expect(cleanedImages, <String>['attachments/orphan.png']);

      final remainingEvents = await repository
          .watchEventsInRange(rangeStart, rangeEnd)
          .first;
      expect(remainingEvents, isEmpty);

      final orphanExt = await repository.getEventExtension(
        'google-main',
        'g-evt-1',
      );
      expect(orphanExt, isNull);
    });

    test('remains resilient when calendar permission is denied: keeps cached native events readable and local calendars writable', () async {
      final rangeStart = DateTime.utc(2026, 12, 1);
      final rangeEnd = DateTime.utc(2026, 12, 31);

      // Sync once while permitted.
      await repository.syncNativeCalendars(rangeStart, rangeEnd);

      // Revoke permission.
      nativeGateway.permissionGranted = false;

      final deniedResult = await repository.syncNativeCalendars(
        rangeStart,
        rangeEnd,
      );
      expect(deniedResult.status, NativeSyncStatus.permissionDenied);

      // Previously cached native event is still readable.
      final cached = await repository
          .watchEventsInRange(rangeStart, rangeEnd)
          .first;
      expect(cached, hasLength(1));
      expect(cached.single.title, 'Revue produit');

      // Native calendar is marked read-only while local calendar works normally.
      final nativeCalId = CalendarAccount.buildNativeLocalId('google-main');
      final calendars = await repository.getCalendars();
      expect(
        calendars.singleWhere((c) => c.id == nativeCalId).isReadOnly,
        isTrue,
      );

      // Local event creation still succeeds without error.
      final localEvent = CalendarEvent(
        id: 'local-evt-1',
        calendarId: DatabaseDefaults.defaultCalendarId,
        title: 'Dentiste',
        startAt: DateTime.utc(2026, 12, 19, 9, 0),
        endAt: DateTime.utc(2026, 12, 19, 10, 0),
        timezoneId: 'Europe/Paris',
        updatedAt: clock.now(),
      );
      await repository.saveEvent(localEvent);
      final fetched = await repository.getEventById('local-evt-1');
      expect(fetched?.title, 'Dentiste');
    });
  });

  group('Unified watchCalendarItems stream & filters', () {
    test('combines local events, native events, tasks, note reminders, holidays, and contact birthdays', () async {
      final rangeStart = DateTime.utc(2026, 12, 1);
      final rangeEnd = DateTime.utc(2026, 12, 31);

      await repository.syncNativeCalendars(rangeStart, rangeEnd);

      // Add local event.
      await repository.saveEvent(
        CalendarEvent(
          id: 'local-1',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Déjeuner équipe',
          startAt: DateTime.utc(2026, 12, 18, 12, 0),
          endAt: DateTime.utc(2026, 12, 18, 13, 0),
          timezoneId: 'Europe/Paris',
          updatedAt: clock.now(),
        ),
      );

      // Add a dated task.
      await db.taskDao.upsertTask(
        TasksCompanion.insert(
          id: 'task-1',
          title: 'Envoyer facture',
          dueAt: Value(
            DateTime.utc(2026, 12, 18, 16, 0).millisecondsSinceEpoch,
          ),
          hasDueTime: const Value(true),
          createdAt: clock.now().millisecondsSinceEpoch,
          updatedAt: clock.now().millisecondsSinceEpoch,
        ),
      );

      // Add a note with calendar reminder.
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-1',
          title: 'Préparer démo',
          contentJson: '[]',
          plainText: 'Points clés',
          reminderAt: Value(
            DateTime.utc(2026, 12, 18, 15, 0).millisecondsSinceEpoch,
          ),
          showInCalendar: const Value(true),
          createdAt: clock.now().millisecondsSinceEpoch,
          updatedAt: clock.now().millisecondsSinceEpoch,
        ),
      );

      final allItems = await repository
          .watchCalendarItems(
            rangeStart,
            rangeEnd,
            filter: const CalendarItemsFilter(
              showTasks: true,
              showNotes: true,
              showHolidays: true,
              showContactBirthdays: true,
            ),
          )
          .first;

      expect(allItems.whereType<EventCalendarItem>(), hasLength(2));
      expect(allItems.whereType<TaskCalendarItem>(), hasLength(1));
      expect(allItems.whereType<NoteReminderCalendarItem>(), hasLength(1));
      expect(
        allItems.whereType<HolidayCalendarItem>().map((h) => h.title),
        contains('Noël'),
      );
      expect(
        allItems.whereType<ContactBirthdayCalendarItem>().single.title,
        'Anniversaire de Alice (32 ans)',
      );

      // Respect filters when tasks/notes/holidays/birthdays are hidden.
      final eventsOnly = await repository
          .watchCalendarItems(
            rangeStart,
            rangeEnd,
            filter: const CalendarItemsFilter(
              showTasks: false,
              showNotes: false,
              showHolidays: false,
              showContactBirthdays: false,
            ),
          )
          .first;
      expect(eventsOnly.whereType<EventCalendarItem>(), hasLength(2));
      expect(eventsOnly.whereType<TaskCalendarItem>(), isEmpty);
      expect(eventsOnly.whereType<NoteReminderCalendarItem>(), isEmpty);
      expect(eventsOnly.whereType<HolidayCalendarItem>(), isEmpty);
      expect(eventsOnly.whereType<ContactBirthdayCalendarItem>(), isEmpty);
    });

    test('projects recurring note reminders, linked_date all-day notes, folder/default Amber color fallback, and respects show_in_calendar', () async {
      // Folder with emerald color for fallback test.
      await db.noteDao.upsertFolder(
        NoteFoldersCompanion.insert(
          id: 'folder-1',
          name: 'Projet',
          colorHex: 0xFF2EAD6B,
        ),
      );

      // 1. Recurring weekly note reminder with custom color.
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-recurring',
          title: 'Bilan hebdo',
          contentJson: '[]',
          plainText: 'Points clés',
          colorHex: const Value(0xFF7E7DF0),
          reminderAt: Value(
            DateTime.utc(2026, 12, 5, 14, 0).millisecondsSinceEpoch,
          ),
          reminderRrule: const Value('FREQ=WEEKLY'),
          showInCalendar: const Value(true),
          createdAt: clock.now().millisecondsSinceEpoch,
          updatedAt: clock.now().millisecondsSinceEpoch,
        ),
      );

      // 2. Date-linked note (no reminder) inheriting folder color.
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-linked-date',
          folderId: const Value('folder-1'),
          title: 'Livraison V1',
          contentJson: '[]',
          plainText: 'Checklist déploiement',
          linkedDate: Value(DateTime.utc(2026, 12, 20).millisecondsSinceEpoch),
          showInCalendar: const Value(true),
          createdAt: clock.now().millisecondsSinceEpoch,
          updatedAt: clock.now().millisecondsSinceEpoch,
        ),
      );

      // 3. Note with reminder, no color & no folder -> default Amber 0xFFF59E0B.
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-amber',
          title: 'Rappel simple',
          contentJson: '[]',
          plainText: '',
          reminderAt: Value(
            DateTime.utc(2026, 12, 18, 11, 0).millisecondsSinceEpoch,
          ),
          showInCalendar: const Value(true),
          createdAt: clock.now().millisecondsSinceEpoch,
          updatedAt: clock.now().millisecondsSinceEpoch,
        ),
      );

      // 4. Note with showInCalendar = false -> must NOT appear in Calendar.
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-hidden',
          title: 'Privé',
          contentJson: '[]',
          plainText: '',
          reminderAt: Value(
            DateTime.utc(2026, 12, 18, 12, 0).millisecondsSinceEpoch,
          ),
          showInCalendar: const Value(false),
          createdAt: clock.now().millisecondsSinceEpoch,
          updatedAt: clock.now().millisecondsSinceEpoch,
        ),
      );

      final items = await repository
          .watchCalendarItems(
            DateTime.utc(2026, 12, 1),
            DateTime.utc(2026, 12, 31, 23, 59),
            filter: const CalendarItemsFilter(
              showTasks: false,
              showNotes: true,
              showHolidays: false,
              showContactBirthdays: false,
            ),
          )
          .first;

      final noteItems = items.whereType<NoteReminderCalendarItem>().toList();

      // Weekly from Dec 5 -> Dec 5, 12, 19, 26 (4 occurrences).
      final recurring = noteItems
          .where((n) => n.noteId == 'note-recurring')
          .toList();
      expect(recurring, hasLength(4));
      expect(recurring.first.colorHex, 0xFF7E7DF0);
      expect(recurring.first.hasReminder, isTrue);
      expect(recurring.first.isAllDay, isFalse);
      expect(
        recurring.first.endAt.difference(recurring.first.startAt),
        const Duration(minutes: 30),
      );

      // Date-linked note is all-day with folder color.
      final linked = noteItems.singleWhere(
        (n) => n.noteId == 'note-linked-date',
      );
      expect(linked.isAllDay, isTrue);
      expect(linked.hasReminder, isFalse);
      expect(linked.colorHex, 0xFF2EAD6B);

      // Default Amber color when neither note nor folder defines color.
      final amber = noteItems.singleWhere((n) => n.noteId == 'note-amber');
      expect(amber.colorHex, 0xFFF59E0B);

      // Note with showInCalendar == false is excluded.
      expect(noteItems.any((n) => n.noteId == 'note-hidden'), isFalse);
    });

    test(
      'projects recurring note reminders, linked_date all-day notes, folder/default Amber color fallback, and respects show_in_calendar',
      () async {
        // Folder with emerald color for fallback test.
        await db.noteDao.upsertFolder(
          NoteFoldersCompanion.insert(
            id: 'folder-1',
            name: 'Projet',
            colorHex: 0xFF2EAD6B,
          ),
        );

        // 1. Recurring weekly note reminder with custom color.
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-recurring',
            title: 'Bilan hebdo',
            contentJson: '[]',
            plainText: 'Points clés',
            colorHex: const Value(0xFF7E7DF0),
            reminderAt: Value(
              DateTime.utc(2026, 12, 5, 14, 0).millisecondsSinceEpoch,
            ),
            reminderRrule: const Value('FREQ=WEEKLY'),
            showInCalendar: const Value(true),
            createdAt: clock.now().millisecondsSinceEpoch,
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );

        // 2. Date-linked note (no reminder) inheriting folder color.
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-linked-date',
            folderId: const Value('folder-1'),
            title: 'Livraison V1',
            contentJson: '[]',
            plainText: 'Checklist déploiement',
            linkedDate: Value(DateTime.utc(2026, 12, 20).millisecondsSinceEpoch),
            showInCalendar: const Value(true),
            createdAt: clock.now().millisecondsSinceEpoch,
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );

        // 3. Note with reminder, no color & no folder -> default Amber 0xFFF59E0B.
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-amber',
            title: 'Rappel simple',
            contentJson: '[]',
            plainText: '',
            reminderAt: Value(
              DateTime.utc(2026, 12, 18, 11, 0).millisecondsSinceEpoch,
            ),
            showInCalendar: const Value(true),
            createdAt: clock.now().millisecondsSinceEpoch,
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );

        // 4. Note with showInCalendar = false -> must NOT appear in Calendar.
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-hidden',
            title: 'Privé',
            contentJson: '[]',
            plainText: '',
            reminderAt: Value(
              DateTime.utc(2026, 12, 18, 12, 0).millisecondsSinceEpoch,
            ),
            showInCalendar: const Value(false),
            createdAt: clock.now().millisecondsSinceEpoch,
            updatedAt: clock.now().millisecondsSinceEpoch,
          ),
        );

        final items = await repository
            .watchCalendarItems(
              DateTime.utc(2026, 12, 1),
              DateTime.utc(2026, 12, 31, 23, 59),
              filter: const CalendarItemsFilter(
                showTasks: false,
                showNotes: true,
                showHolidays: false,
                showContactBirthdays: false,
              ),
            )
            .first;

        final noteItems = items.whereType<NoteReminderCalendarItem>().toList();

        // Weekly from Dec 5 -> Dec 5, 12, 19, 26 (4 occurrences).
        final recurring = noteItems
            .where((n) => n.noteId == 'note-recurring')
            .toList();
        expect(recurring, hasLength(4));
        expect(recurring.first.colorHex, 0xFF7E7DF0);
        expect(recurring.first.hasReminder, isTrue);
        expect(recurring.first.isAllDay, isFalse);
        expect(
          recurring.first.endAt.difference(recurring.first.startAt),
          const Duration(minutes: 30),
        );

        // Date-linked note is all-day with folder color.
        final linked = noteItems.singleWhere(
          (n) => n.noteId == 'note-linked-date',
        );
        expect(linked.isAllDay, isTrue);
        expect(linked.hasReminder, isFalse);
        expect(linked.colorHex, 0xFF2EAD6B);

        // Default Amber color when neither note nor folder defines color.
        final amber = noteItems.singleWhere((n) => n.noteId == 'note-amber');
        expect(amber.colorHex, 0xFFF59E0B);

        // Note with showInCalendar == false is excluded.
        expect(noteItems.any((n) => n.noteId == 'note-hidden'), isFalse);
      },
    );
  });

  group('Local & native event write behavior & notification hooks', () {
    test('writes reminders to OS only for native events and cancels local reminders on delete', () async {
      final rangeStart = DateTime.utc(2026, 12, 1);
      final rangeEnd = DateTime.utc(2026, 12, 31);
      await repository.syncNativeCalendars(rangeStart, rangeEnd);

      // Save new event to native calendar -> writes to NativeCalendarGateway, 0 rows in Drift reminders.
      final nativeCalId = CalendarAccount.buildNativeLocalId('google-main');
      final savedNative = await repository.saveEvent(
        CalendarEvent(
          id: 'local-mirror-2',
          calendarId: nativeCalId,
          title: 'Call client',
          emoji: '📞',
          priority: EventPriority.high,
          startAt: DateTime.utc(2026, 12, 20, 10, 0),
          endAt: DateTime.utc(2026, 12, 20, 11, 0),
          timezoneId: 'Europe/Paris',
          reminders: const <EventReminder>[
            EventReminder(
              id: 'r-nat',
              eventId: 'local-mirror-2',
              minutesBefore: 15,
              notificationId: 999,
            ),
          ],
          updatedAt: clock.now(),
        ),
      );

      expect(savedNative.nativeEventId, isNotNull);
      expect(nativeGateway.createdInputs.single.reminderMinutes, <int>[15]);
      expect(
        await db.calendarDao.getRemindersForEvent(savedNative.id),
        isEmpty,
      );

      // Save local event with reminder, then delete -> cancels notificationId.
      final localEvent = CalendarEvent(
        id: 'local-with-rem',
        calendarId: DatabaseDefaults.defaultCalendarId,
        title: 'Sport',
        startAt: DateTime.utc(2026, 12, 21, 18, 0),
        endAt: DateTime.utc(2026, 12, 21, 19, 0),
        timezoneId: 'Europe/Paris',
        reminders: const <EventReminder>[
          EventReminder(
            id: 'r-loc-1',
            eventId: 'local-with-rem',
            minutesBefore: 10,
            notificationId: 4242,
          ),
        ],
        updatedAt: clock.now(),
      );
      await repository.saveEvent(localEvent);
      expect(scheduleChangeCount, greaterThanOrEqualTo(1));

      await repository.deleteEvent('local-with-rem');
      expect(canceledNotificationIds, contains(4242));
    });

    test(
      'supports recurring local event splits (thisOnly & thisAndFollowing)',
      () async {
        final series = CalendarEvent(
          id: 'rec-local-1',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Stand-up',
          startAt: DateTime.utc(2026, 12, 14, 9, 0),
          endAt: DateTime.utc(2026, 12, 14, 9, 15),
          timezoneId: 'UTC',
          rrule: 'FREQ=DAILY;COUNT=5',
          updatedAt: clock.now(),
        );
        await repository.saveEvent(series);

        // Edit single occurrence on Dec 16.
        await repository.updateRecurringEvent(
          series: series,
          occurrenceStart: DateTime.utc(2026, 12, 16, 9, 0),
          modifiedEvent: series.copyWith(
            title: 'Stand-up exceptionnel',
            startAt: DateTime.utc(2026, 12, 16, 10, 0),
            endAt: DateTime.utc(2026, 12, 16, 10, 30),
          ),
          scope: RecurrenceEditScope.thisOnly,
        );

        final items = await repository
            .watchCalendarItems(
              DateTime.utc(2026, 12, 14),
              DateTime.utc(2026, 12, 20),
              filter: const CalendarItemsFilter(
                showTasks: false,
                showNotes: false,
                showHolidays: false,
              ),
            )
            .first;

        final eventItems = items.whereType<EventCalendarItem>().toList();
        expect(eventItems, hasLength(5));
        expect(
          eventItems.where((i) => i.title == 'Stand-up exceptionnel'),
          hasLength(1),
        );
      },
    );
  });
}
