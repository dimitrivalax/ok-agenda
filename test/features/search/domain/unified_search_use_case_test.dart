// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/notes/data/note_repository_impl.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/search/domain/search_models.dart';
import 'package:ok_agenda/features/search/domain/unified_search_use_case.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/tasks/data/task_repository_impl.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

import '../../calendar/calendar_fakes.dart';

void main() {
  group('UnifiedSearchUseCase', () {
    late AppDatabase db;
    late FixedClock clock;
    late CalendarRepositoryImpl calendarRepo;
    late TaskRepositoryImpl taskRepo;
    late NoteRepositoryImpl noteRepo;
    late UnifiedSearchUseCase useCase;

    setUp(() async {
      db = AppDatabase.memory();
      clock = FixedClock(DateTime.utc(2026, 12, 18, 9, 0));
      final tzService = TimezoneService();
      final rruleEngine = RruleEngine(timezoneService: tzService);
      final holidayService = HolidayService();
      final fakeNative = FakeNativeCalendarGateway();
      final fakeContacts = FakeContactsGateway(
        birthdays: const <ContactBirthday>[
          ContactBirthday(
            contactId: 'c1',
            displayName: 'Élodie Martin',
            month: 12,
            day: 24,
            birthYear: 1994,
          ),
        ],
      );

      calendarRepo = CalendarRepositoryImpl(
        calendarDao: db.calendarDao,
        taskDao: db.taskDao,
        noteDao: db.noteDao,
        nativeCalendarGateway: fakeNative,
        contactsGateway: fakeContacts,
        rruleEngine: rruleEngine,
        holidayService: holidayService,
        clock: clock,
      );
      taskRepo = TaskRepositoryImpl(
        taskDao: db.taskDao,
        rruleEngine: rruleEngine,
        clock: clock,
      );
      noteRepo = NoteRepositoryImpl(
        noteDao: db.noteDao,
        taskRepository: taskRepo,
        mediaStorage: FakeLocalMediaStorage(Directory.systemTemp),
        clock: clock,
      );
      useCase = UnifiedSearchUseCase(
        calendarRepository: calendarRepo,
        taskRepository: taskRepo,
        noteRepository: noteRepo,
        clock: clock,
      );

      // Seed Events (title, location, attendee, recurring daily)
      await calendarRepo.saveEvent(
        CalendarEvent(
          id: 'ev-reunion',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Réunion Architecture',
          location: 'Salle Étoile, Paris',
          description: 'Validation du sprint',
          startAt: DateTime.utc(2026, 12, 19, 10, 0),
          endAt: DateTime.utc(2026, 12, 19, 11, 0),
          attendees: const <EventAttendee>[
            EventAttendee(name: 'Chloé Dupont', email: 'chloe@example.com'),
          ],
          updatedAt: clock.now(),
        ),
      );
      await calendarRepo.saveEvent(
        CalendarEvent(
          id: 'ev-daily',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Standup quotidien',
          startAt: DateTime.utc(2026, 12, 1, 9, 0),
          endAt: DateTime.utc(2026, 12, 1, 9, 15),
          rrule: 'FREQ=DAILY',
          updatedAt: clock.now(),
        ),
      );

      // Seed Tasks (title, subtask, list name)
      await taskRepo.saveTask(
        TaskItem(
          id: 'task-reunion',
          listId: DatabaseDefaults.defaultTaskListWorkId,
          title: 'Préparer ordre du jour réunion',
          description: 'Inclure les métriques de performance',
          dueAt: DateTime.utc(2026, 12, 19),
          subtasks: const <SubTask>[
            SubTask(
              id: 'sub-1',
              taskId: 'task-reunion',
              title: 'Vérifier les schémas SQLite',
            ),
          ],
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );
      await taskRepo.saveTask(
        TaskItem(
          id: 'task-groceries',
          listId: DatabaseDefaults.defaultTaskListShoppingId,
          title: 'Acheter du café',
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );

      // Seed Notes (title, checklist plainText, folder, tag)
      final folder = await noteRepo.saveFolder(
        const NoteFolder(
          id: 'folder-proj',
          name: 'Projets Stratégiques',
          colorHex: 0xFF2F7CF6,
        ),
      );
      final tag = await noteRepo.saveTag(
        const NoteTag(
          id: 'tag-arch',
          name: 'Architecture',
          colorHex: 0xFFF2542D,
        ),
      );
      await noteRepo.saveNote(
        NoteItem(
          id: 'note-reunion',
          folderId: folder.id,
          title: 'Compte-rendu Réunion',
          blocks: const <NoteBlock>[
            ChecklistBlock(
              id: 'b-chk-1',
              items: <ChecklistItem>[
                ChecklistItem(id: 'ci-1', text: 'Valider licence EUPL-1.2'),
              ],
            ),
          ],
          plainText: 'Valider licence EUPL-1.2',
          tags: <NoteTag>[tag],
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'finds matches across all 3 modules ignoring case and accents',
      () async {
        final result = await useCase.search('reunion');

        expect(result.countFor(SearchTab.events), 1);
        expect(result.events.first.item.title, 'Réunion Architecture');
        expect(result.countFor(SearchTab.tasks), 1);
        expect(result.tasks.first.task.id, 'task-reunion');
        expect(result.countFor(SearchTab.notes), 1);
        expect(result.notes.first.note.id, 'note-reunion');
      },
    );

    test(
      'indexes event location, attendees, holidays, and contact birthdays',
      () async {
        final byLocation = await useCase.search('etoile');
        expect(
          byLocation.events.map((e) => e.item.title),
          contains('Réunion Architecture'),
        );

        final byAttendee = await useCase.search('chloe');
        expect(byAttendee.events.length, 1);
        expect(byAttendee.events.first.matchedContext, contains('Chloé'));

        final byHoliday = await useCase.search(
          'noel',
          settings: const AppSettings(
            holidaysEnabled: true,
            holidayCountryCode: 'FR',
          ),
        );
        expect(
          byHoliday.events.any(
            (e) => e.item is HolidayCalendarItem && e.item.title == 'Noël',
          ),
          isTrue,
        );

        final byBirthday = await useCase.search(
          'elodie',
          settings: const AppSettings(contactsSyncEnabled: true),
        );
        expect(
          byBirthday.events.any((e) => e.item is ContactBirthdayCalendarItem),
          isTrue,
        );
      },
    );

    test('indexes task subtasks and list names, and note checklists, folders, and tags', () async {
      final bySubtask = await useCase.search('sqlite');
      expect(bySubtask.tasks.length, 1);
      expect(
        bySubtask.tasks.first.matchedSubtaskTitle,
        'Vérifier les schémas SQLite',
      );

      final byList = await useCase.search('courses');
      expect(byList.tasks.map((t) => t.task.id), <String>['task-groceries']);

      final byChecklist = await useCase.search('eupl');
      expect(byChecklist.notes.map((n) => n.note.id), <String>['note-reunion']);

      final byFolder = await useCase.search('strategiques');
      expect(byFolder.notes.map((n) => n.note.id), <String>['note-reunion']);

      final byTag = await useCase.search('architecture');
      expect(byTag.notes.map((n) => n.note.id), <String>['note-reunion']);
    });

    test('bounds repetitive recurring event occurrences while keeping past and future context', () async {
      final result = await useCase.search('standup');
      expect(
        result.events.length,
        UnifiedSearchUseCase.maxPastOccurrencesPerSeries +
            UnifiedSearchUseCase.maxFutureOccurrencesPerSeries,
      );
      // Verify unique IDs and chronological sort
      final ids = result.events.map((e) => e.item.id).toSet();
      expect(ids.length, result.events.length);
      for (var i = 1; i < result.events.length; i++) {
        expect(
          result.events[i].startAt.isBefore(result.events[i - 1].startAt),
          isFalse,
        );
      }
    });

    test('loadUpcomingPreview returns upcoming events, open tasks, and recent notes', () async {
      final preview = await useCase.loadUpcomingPreview();
      expect(preview.events, isNotEmpty);
      expect(preview.tasks.length, 2);
      expect(preview.notes.length, 1);
    });
  });
}
