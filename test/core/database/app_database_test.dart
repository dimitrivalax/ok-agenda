// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 12, 18, 8, 30);
  final fixedNowMs = fixedNow.millisecondsSinceEpoch;

  group('AppDatabase schema and seeding', () {
    test(
      'creates all 15 tables, required indexes, and enables foreign keys',
      () async {
        final db = AppDatabase.memory(clock: FixedClock(fixedNow));
        addTearDown(db.close);

        final tableRows = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' "
              "AND name NOT LIKE 'sqlite_%'",
            )
            .get();
        final tableNames = tableRows
            .map((row) => row.read<String>('name'))
            .toSet();

        expect(
          tableNames,
          containsAll(<String>[
            'local_calendars',
            'events',
            'event_extensions',
            'reminders',
            'task_lists',
            'tasks',
            'subtasks',
            'note_folders',
            'note_tags',
            'notes',
            'note_tag_links',
            'note_attachments',
            'holiday_cache',
            'weather_cache',
            'app_settings',
          ]),
        );

        final indexRows = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'index' "
              "AND name NOT LIKE 'sqlite_%'",
            )
            .get();
        final indexNames = indexRows
            .map((row) => row.read<String>('name'))
            .toSet();

        expect(
          indexNames,
          containsAll(<String>[
            'idx_events_native_event_id',
            'idx_events_start_at',
            'idx_events_end_at',
            'idx_tasks_is_completed',
            'idx_tasks_due_at',
            'idx_notes_is_pinned',
            'idx_notes_reminder_at',
            'idx_notes_updated_at',
            'idx_holiday_cache_date_iso',
          ]),
        );

        final fkRow = await db.customSelect('PRAGMA foreign_keys').getSingle();
        expect(fkRow.read<int>('foreign_keys'), 1);
      },
    );

    test(
      'seeds Mon agenda, singleton app_settings, and default task lists',
      () async {
        final db = AppDatabase.memory(clock: FixedClock(fixedNow));
        addTearDown(db.close);

        final calendars = await db.calendarDao.getCalendars();
        expect(calendars, hasLength(1));
        final defaultCal = calendars.single;
        expect(defaultCal.id, DatabaseDefaults.defaultCalendarId);
        expect(defaultCal.name, 'Mon agenda');
        expect(defaultCal.colorHex, DatabaseDefaults.defaultCalendarColorHex);
        expect(defaultCal.sourceType, 'local');
        expect(defaultCal.isVisible, isTrue);
        expect(defaultCal.isDefault, isTrue);
        expect(defaultCal.isReadOnly, isFalse);
        expect(defaultCal.createdAt, fixedNowMs);

        final settings = await db.settingsDao.getSettings();
        expect(settings.id, 1);
        expect(settings.themeMode, 'system');
        expect(settings.localeCode, 'fr');
        expect(settings.firstDayOfWeek, 1);
        expect(settings.weekendDaysJson, '[6,7]');
        expect(settings.showWeekNumbers, isFalse);
        expect(settings.showImportantDatesInMonth, isTrue);
        expect(settings.lockTimezone, isFalse);
        expect(settings.lockedTimezoneId, isNull);
        expect(settings.defaultReminderMinutes, 10);
        expect(settings.allDayReminderMinutes, 540);
        expect(settings.notificationsEnabled, isTrue);
        expect(settings.contactsSyncEnabled, isFalse);
        expect(settings.holidayCountryCode, 'FR');
        expect(settings.holidaysEnabled, isTrue);
        expect(settings.showIgnoredEvents, isTrue);
        expect(settings.showTasksInCalendar, isTrue);
        expect(settings.showNotesInCalendar, isTrue);
        expect(settings.weatherUseGps, isTrue);
        expect(settings.weatherManualCity, isNull);
        expect(settings.weatherManualLat, isNull);
        expect(settings.weatherManualLon, isNull);
        expect(settings.weatherUnit, 'celsius');

        final lists = await db.taskDao.getTaskLists();
        expect(lists.map((l) => l.name).toList(), <String>[
          'Personnel',
          'Travail',
          'Courses',
        ]);
        expect(lists.map((l) => l.sortOrder).toList(), <int>[0, 1, 2]);
      },
    );

    test('can disable default task lists seeding in test mode while keeping calendar and settings', () async {
      final db = AppDatabase.memory(
        seedDefaultTaskLists: false,
        clock: FixedClock(fixedNow),
      );
      addTearDown(db.close);

      expect(await db.calendarDao.getCalendars(), hasLength(1));
      expect((await db.settingsDao.getSettings()).id, 1);
      expect(await db.taskDao.getTaskLists(), isEmpty);
    });
  });

  group('Foreign key constraints (CASCADE / SET NULL / UNIQUE)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.memory(
        seedDefaultTaskLists: false,
        clock: FixedClock(fixedNow),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('rejects event referencing unknown calendar_id', () async {
      await expectLater(
        db.calendarDao.upsertEvent(
          EventsCompanion.insert(
            id: 'evt-invalid',
            calendarId: 'missing-calendar',
            title: 'Orphan event',
            startAt: fixedNowMs,
            endAt: fixedNowMs + 3600000,
            timezoneId: 'Europe/Paris',
            updatedAt: fixedNowMs,
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('deleting an event cascades to reminders and sets notes.linked_event_id to NULL', () async {
      await db.calendarDao.upsertEvent(
        EventsCompanion.insert(
          id: 'evt-1',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Dentiste',
          startAt: fixedNowMs,
          endAt: fixedNowMs + 3600000,
          timezoneId: 'Europe/Paris',
          updatedAt: fixedNowMs,
        ),
      );
      await db.calendarDao.upsertReminder(
        RemindersCompanion.insert(
          id: 'rem-1',
          eventId: 'evt-1',
          minutesBefore: 10,
          notificationId: 1001,
        ),
      );
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-1',
          title: 'Notes rendez-vous',
          contentJson: '[]',
          plainText: '',
          linkedEventId: const Value('evt-1'),
          createdAt: fixedNowMs,
          updatedAt: fixedNowMs,
        ),
      );

      await db.calendarDao.deleteEvent('evt-1');

      expect(await db.calendarDao.getRemindersForEvent('evt-1'), isEmpty);
      final note = await db.noteDao.getNoteById('note-1');
      expect(note, isNotNull);
      expect(note!.linkedEventId, isNull);
    });

    test(
      'deleting a calendar cascades to its events and their reminders',
      () async {
        await db.calendarDao.upsertCalendar(
          LocalCalendarsCompanion.insert(
            id: 'cal-2',
            name: 'Sport',
            colorHex: 0xFF2EAD6B,
            sourceType: 'local',
            createdAt: fixedNowMs,
          ),
        );
        await db.calendarDao.upsertEvent(
          EventsCompanion.insert(
            id: 'evt-sport',
            calendarId: 'cal-2',
            title: 'Course',
            startAt: fixedNowMs,
            endAt: fixedNowMs + 3600000,
            timezoneId: 'Europe/Paris',
            updatedAt: fixedNowMs,
          ),
        );
        await db.calendarDao.upsertReminder(
          RemindersCompanion.insert(
            id: 'rem-sport',
            eventId: 'evt-sport',
            minutesBefore: 15,
            notificationId: 2001,
          ),
        );

        await db.calendarDao.deleteCalendar('cal-2');

        expect(await db.calendarDao.getEventById('evt-sport'), isNull);
        expect(await db.calendarDao.getRemindersForEvent('evt-sport'), isEmpty);
      },
    );

    test(
      'deleting a task list sets tasks.list_id to NULL without deleting tasks',
      () async {
        await db.taskDao.upsertTaskList(
          TaskListsCompanion.insert(
            id: 'list-custom',
            name: 'Projet',
            colorHex: 0xFFF2542D,
            iconName: 'folder',
            createdAt: fixedNowMs,
          ),
        );
        await db.taskDao.upsertTask(
          TasksCompanion.insert(
            id: 'task-1',
            listId: const Value('list-custom'),
            title: 'Préparer la démo',
            createdAt: fixedNowMs,
            updatedAt: fixedNowMs,
          ),
        );

        await db.taskDao.deleteTaskList('list-custom');

        final task = await db.taskDao.getTaskById('task-1');
        expect(task, isNotNull);
        expect(task!.listId, isNull);
      },
    );

    test('deleting a task cascades to its subtasks', () async {
      await db.taskDao.upsertTask(
        TasksCompanion.insert(
          id: 'task-parent',
          title: 'Courses',
          createdAt: fixedNowMs,
          updatedAt: fixedNowMs,
        ),
      );
      await db.taskDao.upsertSubtask(
        SubtasksCompanion.insert(
          id: 'sub-1',
          taskId: 'task-parent',
          title: 'Lait',
        ),
      );
      await db.taskDao.upsertSubtask(
        SubtasksCompanion.insert(
          id: 'sub-2',
          taskId: 'task-parent',
          title: 'Pain',
        ),
      );

      await db.taskDao.deleteTask('task-parent');

      expect(await db.taskDao.getSubtasksForTask('task-parent'), isEmpty);
    });

    test('deleting a note folder sets notes.folder_id to NULL without deleting notes', () async {
      await db.noteDao.upsertFolder(
        NoteFoldersCompanion.insert(
          id: 'folder-1',
          name: 'Idées',
          colorHex: 0xFF7E7DF0,
        ),
      );
      await db.noteDao.upsertNote(
        NotesCompanion.insert(
          id: 'note-in-folder',
          folderId: const Value('folder-1'),
          title: 'Architecture',
          contentJson: '[]',
          plainText: 'Architecture',
          createdAt: fixedNowMs,
          updatedAt: fixedNowMs,
        ),
      );

      await db.noteDao.deleteFolder('folder-1');

      final note = await db.noteDao.getNoteById('note-in-folder');
      expect(note, isNotNull);
      expect(note!.folderId, isNull);
    });

    test(
      'deleting a note cascades to note_tag_links and note_attachments',
      () async {
        await db.noteDao.upsertTag(
          NoteTagsCompanion.insert(
            id: 'tag-1',
            name: 'urgent',
            colorHex: 0xFFE53935,
          ),
        );
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-cascade',
            title: 'Checklist',
            contentJson: '[]',
            plainText: 'Checklist',
            createdAt: fixedNowMs,
            updatedAt: fixedNowMs,
          ),
        );
        await db.noteDao.addTagToNote('note-cascade', 'tag-1');
        await db.noteDao.upsertAttachment(
          NoteAttachmentsCompanion.insert(
            id: 'att-1',
            noteId: 'note-cascade',
            filePath: 'notes/img1.jpg',
            mimeType: 'image/jpeg',
            createdAt: fixedNowMs,
          ),
        );

        await db.noteDao.deleteNote('note-cascade');

        expect(await db.noteDao.getTagLinksForNote('note-cascade'), isEmpty);
        expect(await db.noteDao.getAttachmentsForNote('note-cascade'), isEmpty);
      },
    );

    test(
      'deleting a note tag cascades to note_tag_links while preserving note',
      () async {
        await db.noteDao.upsertTag(
          NoteTagsCompanion.insert(
            id: 'tag-del',
            name: 'temp',
            colorHex: 0xFF64748B,
          ),
        );
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'note-keep',
            title: 'Gardée',
            contentJson: '[]',
            plainText: 'Gardée',
            createdAt: fixedNowMs,
            updatedAt: fixedNowMs,
          ),
        );
        await db.noteDao.addTagToNote('note-keep', 'tag-del');

        await db.noteDao.deleteTag('tag-del');

        expect(await db.noteDao.getNoteById('note-keep'), isNotNull);
        expect(await db.noteDao.getTagLinksForNote('note-keep'), isEmpty);
      },
    );

    test('enforces UNIQUE constraint on note_tags.name', () async {
      await db.noteDao.upsertTag(
        NoteTagsCompanion.insert(
          id: 'tag-a',
          name: 'Maison',
          colorHex: 0xFF2F7CF6,
        ),
      );
      await expectLater(
        db.noteDao.upsertTag(
          NoteTagsCompanion.insert(
            id: 'tag-b',
            name: 'Maison',
            colorHex: 0xFF2EAD6B,
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('Reactive DAO streams', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.memory(
        seedDefaultTaskLists: false,
        clock: FixedClock(fixedNow),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'CalendarDao streams react to events, reminders, and extensions',
      () async {
        final rangeStart = DateTime.utc(2026, 12, 18).millisecondsSinceEpoch;
        final rangeEnd = DateTime.utc(2026, 12, 19).millisecondsSinceEpoch;

        final eventsIterator = StreamIterator(
          db.calendarDao.watchEventsInRange(
            rangeStart,
            rangeEnd,
            includeIgnored: false,
          ),
        );
        addTearDown(eventsIterator.cancel);

        expect(await eventsIterator.moveNext(), isTrue);
        expect(eventsIterator.current, isEmpty);

        await db.calendarDao.upsertEvent(
          EventsCompanion.insert(
            id: 'evt-stream',
            calendarId: DatabaseDefaults.defaultCalendarId,
            title: 'Réunion',
            startAt: fixedNowMs,
            endAt: fixedNowMs + 3600000,
            timezoneId: 'Europe/Paris',
            updatedAt: fixedNowMs,
          ),
        );
        expect(await eventsIterator.moveNext(), isTrue);
        expect(eventsIterator.current, hasLength(1));

        await db.calendarDao.softDeleteEvent('evt-stream', fixedNowMs + 1000);
        expect(await eventsIterator.moveNext(), isTrue);
        expect(eventsIterator.current, isEmpty);

        // Reminders replacement
        await db.calendarDao.replaceRemindersForEvent(
          'evt-stream',
          <RemindersCompanion>[
            RemindersCompanion.insert(
              id: 'r1',
              eventId: 'evt-stream',
              minutesBefore: 30,
              notificationId: 301,
            ),
            RemindersCompanion.insert(
              id: 'r2',
              eventId: 'evt-stream',
              minutesBefore: 5,
              notificationId: 302,
            ),
          ],
        );
        final reminders = await db.calendarDao
            .watchRemindersForEvent('evt-stream')
            .first;
        expect(reminders.map((r) => r.minutesBefore).toList(), <int>[5, 30]);

        // Native event extension stream
        const nativeKey = 'cal1::evt99';
        await db.calendarDao.upsertEventExtension(
          EventExtensionsCompanion.insert(
            nativeKey: nativeKey,
            eventType: const Value('importantDay'),
            emoji: const Value('🎉'),
            priority: const Value('high'),
            updatedAt: fixedNowMs,
          ),
        );
        final ext = await db.calendarDao.watchEventExtension(nativeKey).first;
        expect(ext?.emoji, '🎉');
        expect(ext?.priority, 'high');
      },
    );

    test('TaskDao streams react to task and subtask mutations', () async {
      final iterator = StreamIterator(
        db.taskDao.watchTasks(isCompleted: false),
      );
      addTearDown(iterator.cancel);

      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isEmpty);

      await db.taskDao.upsertTask(
        TasksCompanion.insert(
          id: 't1',
          title: 'Envoyer rapport',
          dueAt: Value(fixedNowMs),
          createdAt: fixedNowMs,
          updatedAt: fixedNowMs,
        ),
      );
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, hasLength(1));

      await db.taskDao.setTaskCompleted(
        't1',
        isCompleted: true,
        completedAtMs: fixedNowMs + 5000,
        updatedAtMs: fixedNowMs + 5000,
      );
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isEmpty);

      final inRange = await db.taskDao
          .watchTasksInRange(fixedNowMs - 1000, fixedNowMs + 1000)
          .first;
      expect(inRange.single.id, 't1');
    });

    test(
      'NoteDao streams order pinned notes first and filter calendar notes',
      () async {
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'n-normal',
            title: 'Normale',
            contentJson: '[]',
            plainText: 'Normale',
            reminderAt: Value(fixedNowMs),
            showInCalendar: const Value(true),
            createdAt: fixedNowMs,
            updatedAt: fixedNowMs + 2000,
          ),
        );
        await db.noteDao.upsertNote(
          NotesCompanion.insert(
            id: 'n-pinned',
            title: 'Épinglée',
            contentJson: '[]',
            plainText: 'Épinglée',
            isPinned: const Value(true),
            reminderAt: Value(fixedNowMs),
            showInCalendar: const Value(false),
            createdAt: fixedNowMs,
            updatedAt: fixedNowMs + 1000,
          ),
        );

        final ordered = await db.noteDao.watchNotes().first;
        expect(ordered.map((n) => n.id).toList(), <String>[
          'n-pinned',
          'n-normal',
        ]);

        final calendarNotes = await db.noteDao
            .watchCalendarNotesInRange(fixedNowMs - 1000, fixedNowMs + 1000)
            .first;
        expect(calendarNotes.map((n) => n.id).toList(), <String>['n-normal']);

        // Tag join stream
        await db.noteDao.upsertTag(
          NoteTagsCompanion.insert(
            id: 'tag-pro',
            name: 'Pro',
            colorHex: 0xFF2F7CF6,
          ),
        );
        await db.noteDao.setTagsForNote('n-pinned', <String>['tag-pro']);
        final tags = await db.noteDao.watchTagsForNote('n-pinned').first;
        expect(tags.single.name, 'Pro');
      },
    );

    test(
      'CacheDao streams react to holiday cache and singleton weather cache',
      () async {
        await db.cacheDao.replaceHolidaysForYear(
          2026,
          'FR',
          <HolidayCacheCompanion>[
            HolidayCacheCompanion.insert(
              id: 'FR::2026-07-14:bastille',
              dateIso: '2026-07-14',
              name: 'Fête nationale',
              year: 2026,
            ),
            HolidayCacheCompanion.insert(
              id: 'FR:FR-ALSACE:2026-12-26:saint-etienne',
              regionCode: const Value('FR-ALSACE'),
              dateIso: '2026-12-26',
              name: 'Saint-Étienne',
              year: 2026,
            ),
          ],
        );

        final nationalOnly = await db.cacheDao.watchHolidaysForYear(2026).first;
        expect(nationalOnly.map((h) => h.name).toList(), <String>[
          'Fête nationale',
        ]);

        final withAlsace = await db.cacheDao
            .watchHolidaysForYear(2026, regionCode: 'FR-ALSACE')
            .first;
        expect(withAlsace.map((h) => h.name).toList(), <String>[
          'Fête nationale',
          'Saint-Étienne',
        ]);

        final weatherIterator = StreamIterator(db.cacheDao.watchWeatherCache());
        addTearDown(weatherIterator.cancel);

        expect(await weatherIterator.moveNext(), isTrue);
        expect(weatherIterator.current, isNull);

        await db.cacheDao.upsertWeatherCache(
          WeatherCacheCompanion.insert(
            latitude: 48.8566,
            longitude: 2.3522,
            cityName: 'Paris',
            temperatureC: 8.5,
            weatherCode: 2,
            tempMinC: 4.0,
            tempMaxC: 11.0,
            fetchedAt: fixedNowMs,
          ),
        );
        expect(await weatherIterator.moveNext(), isTrue);
        expect(weatherIterator.current?.cityName, 'Paris');

        await db.cacheDao.clearWeatherCache();
        expect(await weatherIterator.moveNext(), isTrue);
        expect(weatherIterator.current, isNull);
      },
    );
  });
}
