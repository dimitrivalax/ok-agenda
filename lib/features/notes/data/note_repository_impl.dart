// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/daos/note_dao.dart';
import 'package:ok_agenda/core/notifications/local_notification_service.dart';
import 'package:ok_agenda/core/storage/local_media_storage.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/notes/data/note_mappers.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/domain/note_repository.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/domain/task_repository.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Drift-backed implementation of [NoteRepository] (`08-SPEC-NOTES.md`).
final class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({
    required this._noteDao,
    required this._clock,
    this._mediaStorage,
    this._taskRepository,
    this._onCancelNotifications,
    this._onScheduleChanged,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final NoteDao _noteDao;
  final Clock _clock;
  final LocalMediaStorage? _mediaStorage;
  final TaskRepository? _taskRepository;
  final CancelNotificationsCallback? _onCancelNotifications;
  final RescheduleNotificationsCallback? _onScheduleChanged;
  final Uuid _uuid;

  // ---------------------------------------------------------------------------
  // Folders
  // ---------------------------------------------------------------------------

  @override
  Stream<List<NoteFolder>> watchFolders() {
    return _noteDao.watchFolders().map(
      (rows) => rows.map(NoteMappers.folderFromRow).toList(),
    );
  }

  @override
  Future<List<NoteFolder>> getFolders() async {
    final rows = await _noteDao.getFolders();
    return rows.map(NoteMappers.folderFromRow).toList();
  }

  @override
  Future<NoteFolder> saveFolder(NoteFolder folder) async {
    final normalized = folder.copyWith(
      id: folder.id.trim().isEmpty ? _uuid.v4() : folder.id,
      name: folder.name.trim(),
    );
    await _noteDao.upsertFolder(NoteMappers.folderToCompanion(normalized));
    return normalized;
  }

  @override
  Future<void> deleteFolder(String folderId) async {
    // FK `ON DELETE SET NULL` keeps notes intact without folder.
    await _noteDao.deleteFolder(folderId);
  }

  // ---------------------------------------------------------------------------
  // Tags
  // ---------------------------------------------------------------------------

  @override
  Stream<List<NoteTag>> watchTags() {
    return _noteDao.watchTags().map(
      (rows) => rows.map(NoteMappers.tagFromRow).toList(),
    );
  }

  @override
  Future<List<NoteTag>> getTags() async {
    final rows = await _noteDao.getTags();
    return rows.map(NoteMappers.tagFromRow).toList();
  }

  @override
  Future<NoteTag> saveTag(NoteTag tag) async {
    final normalizedName = tag.name.trim();
    // Deduplicate against unique name constraint when creating a new tag.
    if (tag.id.trim().isEmpty) {
      final existing = await _noteDao.getTags();
      for (final row in existing) {
        if (row.name.toLowerCase() == normalizedName.toLowerCase()) {
          final updated = NoteTag(
            id: row.id,
            name: normalizedName,
            colorHex: tag.colorHex,
          );
          await _noteDao.upsertTag(NoteMappers.tagToCompanion(updated));
          return updated;
        }
      }
    }
    final normalized = tag.copyWith(
      id: tag.id.trim().isEmpty ? _uuid.v4() : tag.id,
      name: normalizedName,
    );
    await _noteDao.upsertTag(NoteMappers.tagToCompanion(normalized));
    return normalized;
  }

  @override
  Future<void> deleteTag(String tagId) async {
    await _noteDao.deleteTag(tagId);
  }

  // ---------------------------------------------------------------------------
  // Notes
  // ---------------------------------------------------------------------------

  @override
  Stream<List<NoteItem>> watchAllNotes({bool includeArchived = false}) {
    late final StreamController<List<NoteItem>> controller;
    StreamSubscription<List<NoteRow>>? notesSub;
    StreamSubscription<List<NoteTagRow>>? tagsSub;
    StreamSubscription<List<NoteTagLinkRow>>? linksSub;
    StreamSubscription<List<NoteAttachmentRow>>? attachmentsSub;

    List<NoteRow>? latestNotes;
    List<NoteTagRow>? latestTags;
    List<NoteTagLinkRow>? latestLinks;
    List<NoteAttachmentRow>? latestAttachments;

    void emitIfReady() {
      if (controller.isClosed ||
          latestNotes == null ||
          latestTags == null ||
          latestLinks == null ||
          latestAttachments == null) {
        return;
      }
      final tagsById = <String, NoteTag>{
        for (final row in latestTags!) row.id: NoteMappers.tagFromRow(row),
      };
      final tagsByNote = <String, List<NoteTag>>{};
      for (final link in latestLinks!) {
        final tag = tagsById[link.tagId];
        if (tag != null) {
          tagsByNote.putIfAbsent(link.noteId, () => <NoteTag>[]).add(tag);
        }
      }
      for (final list in tagsByNote.values) {
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      }

      final attachmentsByNote = <String, List<NoteAttachment>>{};
      for (final row in latestAttachments!) {
        attachmentsByNote
            .putIfAbsent(row.noteId, () => <NoteAttachment>[])
            .add(NoteMappers.attachmentFromRow(row));
      }

      final items = latestNotes!
          .map(
            (row) => NoteMappers.noteFromRow(
              row,
              tags: tagsByNote[row.id] ?? const <NoteTag>[],
              attachments:
                  attachmentsByNote[row.id] ?? const <NoteAttachment>[],
            ),
          )
          .toList();
      controller.add(items);
    }

    controller = StreamController<List<NoteItem>>(
      onListen: () {
        notesSub = _noteDao.watchNotes(includeArchived: includeArchived).listen(
          (rows) {
            latestNotes = rows;
            emitIfReady();
          },
          onError: controller.addError,
        );
        tagsSub = _noteDao.watchTags().listen((rows) {
          latestTags = rows;
          emitIfReady();
        }, onError: controller.addError);
        linksSub = _noteDao.watchAllTagLinks().listen((rows) {
          latestLinks = rows;
          emitIfReady();
        }, onError: controller.addError);
        attachmentsSub = _noteDao.watchAllAttachments().listen((rows) {
          latestAttachments = rows;
          emitIfReady();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await notesSub?.cancel();
        await tagsSub?.cancel();
        await linksSub?.cancel();
        await attachmentsSub?.cancel();
        await controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Stream<NoteItem?> watchNoteById(String noteId) {
    late final StreamController<NoteItem?> controller;
    StreamSubscription<NoteRow?>? noteSub;
    StreamSubscription<List<NoteTagRow>>? tagsSub;
    StreamSubscription<List<NoteAttachmentRow>>? attachmentsSub;

    NoteRow? latestNote;
    var noteLoaded = false;
    List<NoteTagRow>? latestTags;
    List<NoteAttachmentRow>? latestAttachments;

    void emitIfReady() {
      if (controller.isClosed || !noteLoaded) {
        return;
      }
      if (latestNote == null) {
        controller.add(null);
        return;
      }
      if (latestTags == null || latestAttachments == null) {
        return;
      }
      controller.add(
        NoteMappers.noteFromRow(
          latestNote!,
          tags: latestTags!.map(NoteMappers.tagFromRow).toList(),
          attachments: latestAttachments!
              .map(NoteMappers.attachmentFromRow)
              .toList(),
        ),
      );
    }

    controller = StreamController<NoteItem?>(
      onListen: () {
        noteSub = _noteDao.watchNoteById(noteId).listen((row) {
          latestNote = row;
          noteLoaded = true;
          emitIfReady();
        }, onError: controller.addError);
        tagsSub = _noteDao.watchTagsForNote(noteId).listen((rows) {
          latestTags = rows;
          emitIfReady();
        }, onError: controller.addError);
        attachmentsSub = _noteDao.watchAttachmentsForNote(noteId).listen((
          rows,
        ) {
          latestAttachments = rows;
          emitIfReady();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await noteSub?.cancel();
        await tagsSub?.cancel();
        await attachmentsSub?.cancel();
        await controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Future<NoteItem?> getNoteById(String noteId) async {
    final row = await _noteDao.getNoteById(noteId);
    if (row == null) {
      return null;
    }
    final allTags = await _noteDao.getTags();
    final links = await _noteDao.getTagLinksForNote(noteId);
    final linkedIds = links.map((l) => l.tagId).toSet();
    final tags = allTags
        .where((t) => linkedIds.contains(t.id))
        .map(NoteMappers.tagFromRow)
        .toList();
    final attachmentRows = await _noteDao.getAttachmentsForNote(noteId);
    return NoteMappers.noteFromRow(
      row,
      tags: tags,
      attachments: attachmentRows.map(NoteMappers.attachmentFromRow).toList(),
    );
  }

  @override
  Future<NoteItem> saveNote(NoteItem note) async {
    final nowUtc = _clock.now().toUtc();
    final noteId = note.id.trim().isEmpty ? _uuid.v4() : note.id;
    final previous = await _noteDao.getNoteById(noteId);

    final int? effectiveNotificationId;
    if (note.reminderAt != null && !note.isArchived) {
      effectiveNotificationId =
          note.notificationId ??
          previous?.notificationId ??
          buildNoteNotificationId(noteId);
    } else {
      effectiveNotificationId = null;
    }

    final computedPlainText = NoteDocumentCodec.extractPlainText(note.blocks);
    final normalizedAttachments = <NoteAttachment>[
      for (var i = 0; i < note.attachments.length; i++)
        note.attachments[i].copyWith(
          id: note.attachments[i].id.trim().isEmpty
              ? _uuid.v4()
              : note.attachments[i].id,
          noteId: noteId,
          sortOrder: i,
        ),
    ];

    final saved = note.copyWith(
      id: noteId,
      title: note.title.trim(),
      plainText: computedPlainText,
      reminderRrule: note.reminderRrule?.trim().isEmpty == true
          ? null
          : note.reminderRrule?.trim(),
      notificationId: effectiveNotificationId,
      updatedAt: nowUtc,
      attachments: normalizedAttachments,
    );

    await _noteDao.upsertNote(NoteMappers.noteToCompanion(saved));
    await _noteDao.setTagsForNote(noteId, saved.tags.map((t) => t.id).toList());
    await _noteDao.replaceAttachmentsForNote(
      noteId,
      normalizedAttachments.map(NoteMappers.attachmentToCompanion).toList(),
    );

    if (previous?.notificationId != null &&
        previous!.notificationId != effectiveNotificationId) {
      await _onCancelNotifications?.call(<int>[previous.notificationId!]);
    }
    if (previous?.reminderAt !=
            saved.reminderAt?.toUtc().millisecondsSinceEpoch ||
        previous?.isArchived != saved.isArchived ||
        saved.reminderAt != null) {
      await _onScheduleChanged?.call();
    }

    return saved;
  }

  @override
  Future<void> togglePin(String noteId) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return;
    }
    await saveNote(existing.copyWith(isPinned: !existing.isPinned));
  }

  @override
  Future<void> moveNoteToFolder(String noteId, String? folderId) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return;
    }
    await saveNote(existing.copyWith(folderId: folderId));
  }

  @override
  Future<void> setNoteTags(String noteId, List<String> tagIds) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return;
    }
    final allTags = await getTags();
    final tagsById = <String, NoteTag>{for (final t in allTags) t.id: t};
    final selected = <NoteTag>[
      for (final id in tagIds.toSet())
        if (tagsById.containsKey(id)) tagsById[id]!,
    ];
    await saveNote(existing.copyWith(tags: selected));
  }

  @override
  Future<void> setNoteColor(String noteId, int? colorHex) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return;
    }
    await saveNote(existing.copyWith(colorHex: colorHex));
  }

  @override
  Future<NoteItem?> setNoteReminder(
    String noteId, {
    required DateTime? reminderAt,
    String? reminderRrule,
    required bool showInCalendar,
  }) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return null;
    }
    return saveNote(
      existing.copyWith(
        reminderAt: reminderAt?.toUtc(),
        reminderRrule: reminderAt != null ? reminderRrule : null,
        showInCalendar: showInCalendar,
      ),
    );
  }

  @override
  Future<NoteItem?> setNoteCalendarLink(
    String noteId, {
    String? linkedEventId,
    DateTime? linkedDate,
    bool? showInCalendar,
  }) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return null;
    }
    final normalizedEventId = linkedEventId?.trim().isEmpty == true
        ? null
        : linkedEventId?.trim();
    final normalizedDate = linkedDate != null
        ? DateTime.utc(linkedDate.year, linkedDate.month, linkedDate.day)
        : null;
    return saveNote(
      existing.copyWith(
        linkedEventId: normalizedEventId,
        linkedDate: normalizedDate,
        showInCalendar: showInCalendar ?? existing.showInCalendar,
      ),
    );
  }

  @override
  Future<NoteItem?> duplicateNote(String noteId) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return null;
    }
    final nowUtc = _clock.now().toUtc();
    final newId = _uuid.v4();
    final duplicated = existing.copyWith(
      id: newId,
      isPinned: false,
      reminderAt: null,
      reminderRrule: null,
      notificationId: null,
      linkedEventId: null,
      linkedDate: null,
      createdAt: nowUtc,
      updatedAt: nowUtc,
      attachments: const <NoteAttachment>[],
    );
    return saveNote(duplicated);
  }

  @override
  Future<NoteItem?> deleteNote(String noteId) async {
    final existing = await getNoteById(noteId);
    if (existing == null) {
      return null;
    }
    if (existing.notificationId != null) {
      await _onCancelNotifications?.call(<int>[existing.notificationId!]);
    }
    await _noteDao.deleteNote(noteId);
    if (existing.reminderAt != null) {
      await _onScheduleChanged?.call();
    }
    return existing;
  }

  @override
  Future<void> restoreNote(NoteItem snapshot) async {
    await saveNote(snapshot);
  }

  // ---------------------------------------------------------------------------
  // Attachments
  // ---------------------------------------------------------------------------

  @override
  Future<NoteAttachment?> addAttachmentFromPath(
    String noteId,
    String sourcePath,
  ) async {
    final storage = _mediaStorage;
    if (storage == null) {
      return null;
    }
    final storedPath = await storage.copyImageToStorage(
      sourcePath,
      subdirectory: 'notes',
    );
    final existing = await _noteDao.getAttachmentsForNote(noteId);
    final nextOrder = existing.isEmpty ? 0 : existing.last.sortOrder + 1;
    final attachment = NoteAttachment(
      id: _uuid.v4(),
      noteId: noteId,
      filePath: storedPath,
      mimeType: _mimeTypeForPath(storedPath),
      sortOrder: nextOrder,
      createdAt: _clock.now().toUtc(),
    );
    await _noteDao.upsertAttachment(
      NoteMappers.attachmentToCompanion(attachment),
    );
    return attachment;
  }

  @override
  Future<void> removeAttachment(String attachmentId) async {
    final row = await _noteDao.getAttachmentById(attachmentId);
    if (row == null) {
      return;
    }
    await _noteDao.deleteAttachment(attachmentId);
    await _mediaStorage?.deleteImage(row.filePath);
  }

  // ---------------------------------------------------------------------------
  // Conversion to Task
  // ---------------------------------------------------------------------------

  @override
  Future<String?> convertNoteToTask(String noteId, {String? listId}) async {
    final taskRepo = _taskRepository;
    if (taskRepo == null) {
      return null;
    }
    final note = await getNoteById(noteId);
    if (note == null) {
      return null;
    }

    final nowUtc = _clock.now().toUtc();
    final taskId = _uuid.v4();
    final checklist = NoteDocumentCodec.extractChecklistItems(note.blocks);
    final subtasks = <SubTask>[
      for (var i = 0; i < checklist.length; i++)
        SubTask(
          id: _uuid.v4(),
          taskId: taskId,
          title: checklist[i].text.trim(),
          isCompleted: checklist[i].isChecked,
          sortOrder: i,
        ),
    ];

    final descriptionRaw = checklist.isNotEmpty
        ? NoteDocumentCodec.extractNonChecklistPlainText(note.blocks)
        : note.plainText;
    final normalizedDesc = descriptionRaw.trim().isEmpty
        ? null
        : descriptionRaw.trim();

    String taskTitle = note.title.trim();
    if (taskTitle.isEmpty) {
      final firstLine = note.plainText
          .split('\n')
          .map((line) => line.trim())
          .firstWhere((line) => line.isNotEmpty, orElse: () => '');
      taskTitle = firstLine.isNotEmpty ? firstLine : 'Note';
    }

    final DateTime? dueAt;
    final bool hasDueTime;
    if (note.reminderAt != null) {
      dueAt = note.reminderAt!.toUtc();
      hasDueTime = true;
    } else if (note.linkedDate != null) {
      final d = note.linkedDate!.toUtc();
      dueAt = DateTime.utc(d.year, d.month, d.day);
      hasDueTime = false;
    } else {
      dueAt = null;
      hasDueTime = false;
    }

    final task = TaskItem(
      id: taskId,
      listId: listId,
      title: taskTitle,
      description: normalizedDesc,
      dueAt: dueAt,
      hasDueTime: hasDueTime,
      reminderAt: note.reminderAt?.toUtc(),
      rrule: note.reminderRrule,
      createdAt: nowUtc,
      updatedAt: nowUtc,
      subtasks: subtasks,
    );

    final saved = await taskRepo.saveTask(task);
    return saved.id;
  }

  static int buildNoteNotificationId(String key) {
    return LocalNotificationService.generateNotificationId('note:$key');
  }

  static String _mimeTypeForPath(String path) {
    return switch (p.extension(path).trim().toLowerCase()) {
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      '.gif' => 'image/gif',
      '.heic' || '.heif' => 'image/heic',
      '.bmp' => 'image/bmp',
      _ => 'image/jpeg',
    };
  }
}
