// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/storage/local_media_storage.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/notes/data/note_repository_impl.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/tasks/data/task_repository_impl.dart';
import 'package:path/path.dart' as p;

void main() {
  late FixedClock clock;
  late AppDatabase db;
  late Directory tempRoot;
  late FileLocalMediaStorage mediaStorage;
  late TaskRepositoryImpl taskRepo;
  late NoteRepositoryImpl noteRepo;
  late List<int> canceledNotifications;

  setUp(() async {
    clock = FixedClock(DateTime.utc(2026, 12, 18, 9, 0));
    db = AppDatabase.memory(seedDefaultTaskLists: true, clock: clock);
    tempRoot = await Directory.systemTemp.createTemp('ok_agenda_notes_test_');
    mediaStorage = FileLocalMediaStorage(
      rootDirectoryProvider: () async => tempRoot,
    );
    canceledNotifications = <int>[];
    taskRepo = TaskRepositoryImpl(
      taskDao: db.taskDao,
      rruleEngine: RruleEngine(),
      clock: clock,
    );
    noteRepo = NoteRepositoryImpl(
      noteDao: db.noteDao,
      clock: clock,
      mediaStorage: mediaStorage,
      taskRepository: taskRepo,
      onCancelNotifications: (ids) async => canceledNotifications.addAll(ids),
    );
  });

  tearDown(() async {
    await db.close();
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('NoteRepositoryImpl — CRUD, folders, tags & Undo', () {
    test('saves note with recomputed plain_text, tags, folder, preserves notes on folder delete, and restores deleted snapshot', () async {
      final folder = await noteRepo.saveFolder(
        const NoteFolder(id: 'f-1', name: 'Projets', colorHex: 0xFF2F7CF6),
      );
      final tag = await noteRepo.saveTag(
        const NoteTag(id: '', name: 'Idées', colorHex: 0xFF2EAD6B),
      );
      // Case-insensitive deduplication reuses existing tag ID.
      final dedupTag = await noteRepo.saveTag(
        const NoteTag(id: '', name: 'idées', colorHex: 0xFFF2542D),
      );
      expect(dedupTag.id, tag.id);

      final saved = await noteRepo.saveNote(
        NoteItem(
          id: 'note-1',
          folderId: folder.id,
          title: 'Architecture Notes',
          blocks: const <NoteBlock>[
            HeadingBlock(id: 'h1', level: 1, text: 'Résumé'),
            ParagraphBlock(
              id: 'p1',
              spans: <TextSpanRun>[
                TextSpanRun(text: 'Offline-first ', bold: true),
                TextSpanRun(text: 'Drift'),
              ],
            ),
          ],
          reminderAt: DateTime.utc(2026, 12, 19, 14, 0),
          tags: <NoteTag>[dedupTag],
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

      expect(saved.plainText, 'Résumé\nOffline-first Drift');
      expect(saved.notificationId, isNotNull);

      await noteRepo.togglePin(saved.id);
      expect((await noteRepo.getNoteById(saved.id))!.isPinned, isTrue);

      // Deleting folder sets folderId to null without losing the note.
      await noteRepo.deleteFolder(folder.id);
      final afterFolderDel = await noteRepo.getNoteById(saved.id);
      expect(afterFolderDel, isNotNull);
      expect(afterFolderDel!.folderId, isNull);

      // Deleting note cancels notification and returns restorable snapshot.
      final deleted = await noteRepo.deleteNote(saved.id);
      expect(deleted, isNotNull);
      expect(canceledNotifications, contains(saved.notificationId));
      expect(await noteRepo.getNoteById(saved.id), isNull);

      await noteRepo.restoreNote(deleted!);
      final restored = await noteRepo.getNoteById(saved.id);
      expect(restored, isNotNull);
      expect(restored!.tags.single.id, tag.id);
      expect(restored.plainText, 'Résumé\nOffline-first Drift');
    });
  });

  group('NoteRepositoryImpl — attachments & task conversion', () {
    test('stores image attachment in managed notes directory and cleans up on removal', () async {
      await noteRepo.saveNote(
        NoteItem(
          id: 'note-img',
          title: 'Croquis',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

      final srcFile = File(p.join(tempRoot.path, 'sample.png'));
      await srcFile.writeAsBytes(const <int>[137, 80, 78, 71, 13, 10, 26, 10]);

      final attachment = await noteRepo.addAttachmentFromPath(
        'note-img',
        srcFile.path,
      );
      expect(attachment, isNotNull);
      expect(attachment!.mimeType, 'image/png');
      expect(await mediaStorage.exists(attachment.filePath), isTrue);

      final hydrated = await noteRepo.getNoteById('note-img');
      expect(hydrated!.attachments.length, 1);

      await noteRepo.removeAttachment(attachment.id);
      expect(await mediaStorage.exists(attachment.filePath), isFalse);
      expect((await noteRepo.getNoteById('note-img'))!.attachments, isEmpty);
    });

    test('converts a checklist note into a TaskItem with subtasks preserving check state', () async {
      await noteRepo.saveNote(
        NoteItem(
          id: 'note-checklist',
          title: 'Valise vacances',
          blocks: const <NoteBlock>[
            ParagraphBlock(
              id: 'p1',
              spans: <TextSpanRun>[TextSpanRun(text: 'Départ samedi matin')],
            ),
            ChecklistBlock(
              id: 'c1',
              items: <ChecklistItem>[
                ChecklistItem(id: 'i1', text: 'Passeport', isChecked: true),
                ChecklistItem(id: 'i2', text: 'Chargeur', isChecked: false),
              ],
            ),
          ],
          reminderAt: DateTime.utc(2026, 12, 19, 8, 0),
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

      final taskId = await noteRepo.convertNoteToTask('note-checklist');
      expect(taskId, isNotNull);

      final task = await taskRepo.getTaskById(taskId!);
      expect(task, isNotNull);
      expect(task!.title, 'Valise vacances');
      expect(task.description, 'Départ samedi matin');
      expect(task.dueAt, DateTime.utc(2026, 12, 19, 8, 0));
      expect(task.hasDueTime, isTrue);
      expect(task.subtasks.length, 2);
      expect(task.subtasks[0].title, 'Passeport');
      expect(task.subtasks[0].isCompleted, isTrue);
      expect(task.subtasks[1].title, 'Chargeur');
      expect(task.subtasks[1].isCompleted, isFalse);
    });
  });

  group('NoteRepositoryImpl — reminders & calendar links', () {
    test('sets and clears note reminders with notification cancellation and links note to event or date', () async {
      await noteRepo.saveNote(
        NoteItem(
          id: 'note-cal-1',
          title: 'Ordre du jour',
          createdAt: clock.now().toUtc(),
          updatedAt: clock.now().toUtc(),
        ),
      );

      final withReminder = await noteRepo.setNoteReminder(
        'note-cal-1',
        reminderAt: DateTime.utc(2026, 12, 19, 14, 0),
        reminderRrule: 'FREQ=WEEKLY',
        showInCalendar: true,
      );
      expect(withReminder, isNotNull);
      expect(withReminder!.reminderAt, DateTime.utc(2026, 12, 19, 14, 0));
      expect(withReminder.reminderRrule, 'FREQ=WEEKLY');
      expect(withReminder.showInCalendar, isTrue);
      expect(withReminder.notificationId, isNotNull);

      final previousNotifId = withReminder.notificationId!;
      final cleared = await noteRepo.setNoteReminder(
        'note-cal-1',
        reminderAt: null,
        showInCalendar: true,
      );
      expect(cleared!.reminderAt, isNull);
      expect(cleared.reminderRrule, isNull);
      expect(cleared.notificationId, isNull);
      expect(canceledNotifications, contains(previousNotifId));

      final linkedEvent = await noteRepo.setNoteCalendarLink(
        'note-cal-1',
        linkedEventId: 'evt-42',
        linkedDate: null,
      );
      expect(linkedEvent!.linkedEventId, 'evt-42');
      expect(linkedEvent.linkedDate, isNull);

      final linkedDate = await noteRepo.setNoteCalendarLink(
        'note-cal-1',
        linkedEventId: null,
        linkedDate: DateTime.utc(2026, 12, 24, 15, 30),
        showInCalendar: true,
      );
      expect(linkedDate!.linkedEventId, isNull);
      expect(linkedDate.linkedDate, DateTime.utc(2026, 12, 24));
    });
  });

  group('NoteRepositoryImpl — reminders & calendar links', () {
    test(
      'sets and clears note reminders with notification cancellation and links note to event or date',
      () async {
        await noteRepo.saveNote(
          NoteItem(
            id: 'note-cal-1',
            title: 'Ordre du jour',
            createdAt: clock.now().toUtc(),
            updatedAt: clock.now().toUtc(),
          ),
        );

        final withReminder = await noteRepo.setNoteReminder(
          'note-cal-1',
          reminderAt: DateTime.utc(2026, 12, 19, 14, 0),
          reminderRrule: 'FREQ=WEEKLY',
          showInCalendar: true,
        );
        expect(withReminder, isNotNull);
        expect(withReminder!.reminderAt, DateTime.utc(2026, 12, 19, 14, 0));
        expect(withReminder.reminderRrule, 'FREQ=WEEKLY');
        expect(withReminder.showInCalendar, isTrue);
        expect(withReminder.notificationId, isNotNull);

        final previousNotifId = withReminder.notificationId!;
        final cleared = await noteRepo.setNoteReminder(
          'note-cal-1',
          reminderAt: null,
          showInCalendar: true,
        );
        expect(cleared!.reminderAt, isNull);
        expect(cleared.reminderRrule, isNull);
        expect(cleared.notificationId, isNull);
        expect(canceledNotifications, contains(previousNotifId));

        final linkedEvent = await noteRepo.setNoteCalendarLink(
          'note-cal-1',
          linkedEventId: 'evt-42',
          linkedDate: null,
        );
        expect(linkedEvent!.linkedEventId, 'evt-42');
        expect(linkedEvent.linkedDate, isNull);

        final linkedDate = await noteRepo.setNoteCalendarLink(
          'note-cal-1',
          linkedEventId: null,
          linkedDate: DateTime.utc(2026, 12, 24, 15, 30),
          showInCalendar: true,
        );
        expect(linkedDate!.linkedEventId, isNull);
        expect(linkedDate.linkedDate, DateTime.utc(2026, 12, 24));
      },
    );
  });
}
