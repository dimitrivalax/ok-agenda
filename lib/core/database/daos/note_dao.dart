// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/tables/tables.dart';

part 'note_dao.g.dart';

/// Reactive DAO for notes, folders, tags, tag links, and attachments.
@DriftAccessor(
  tables: [NoteFolders, NoteTags, Notes, NoteTagLinks, NoteAttachments],
)
class NoteDao extends DatabaseAccessor<AppDatabase> with _$NoteDaoMixin {
  NoteDao(super.db);

  // ---------------------------------------------------------------------------
  // Folders
  // ---------------------------------------------------------------------------

  Stream<List<NoteFolderRow>> watchFolders() {
    return (select(noteFolders)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.name),
        ]))
        .watch();
  }

  Future<List<NoteFolderRow>> getFolders() {
    return (select(noteFolders)..orderBy([
          (t) => OrderingTerm(expression: t.sortOrder),
          (t) => OrderingTerm(expression: t.name),
        ]))
        .get();
  }

  Future<void> upsertFolder(NoteFoldersCompanion entry) {
    return into(noteFolders).insertOnConflictUpdate(entry);
  }

  Future<int> deleteFolder(String id) {
    return (delete(noteFolders)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Tags
  // ---------------------------------------------------------------------------

  Stream<List<NoteTagRow>> watchTags() {
    return (select(
      noteTags,
    )..orderBy([(t) => OrderingTerm(expression: t.name)])).watch();
  }

  Future<List<NoteTagRow>> getTags() {
    return (select(
      noteTags,
    )..orderBy([(t) => OrderingTerm(expression: t.name)])).get();
  }

  Future<void> upsertTag(NoteTagsCompanion entry) {
    return into(noteTags).insertOnConflictUpdate(entry);
  }

  Future<int> deleteTag(String id) {
    return (delete(noteTags)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Notes
  // ---------------------------------------------------------------------------

  Stream<List<NoteRow>> watchNotes({
    String? folderId,
    bool includeArchived = false,
  }) {
    final query = select(notes)
      ..where((t) {
        Expression<bool> predicate = const Constant(true);
        if (!includeArchived) {
          predicate = predicate & t.isArchived.equals(false);
        }
        if (folderId != null) {
          predicate = predicate & t.folderId.equals(folderId);
        }
        return predicate;
      })
      ..orderBy([
        (t) => OrderingTerm(expression: t.isPinned, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  /// Watches non-archived notes visible in the calendar whose reminder,
  /// recurring reminder series, or linked date falls inside `[rangeStartMs, rangeEndMs]`.
  Stream<List<NoteRow>> watchCalendarNotesInRange(
    int rangeStartMs,
    int rangeEndMs,
  ) {
    return (select(notes)
          ..where((t) {
            final reminderInRange =
                t.reminderAt.isNotNull() &
                t.reminderAt.isBiggerOrEqualValue(rangeStartMs) &
                t.reminderAt.isSmallerOrEqualValue(rangeEndMs);
            final recurringReminder =
                t.reminderRrule.isNotNull() &
                t.reminderAt.isNotNull() &
                t.reminderAt.isSmallerOrEqualValue(rangeEndMs);
            final linkedDateInRange =
                t.linkedDate.isNotNull() &
                t.linkedDate.isBiggerOrEqualValue(rangeStartMs) &
                t.linkedDate.isSmallerOrEqualValue(rangeEndMs);
            return t.isArchived.equals(false) &
                t.showInCalendar.equals(true) &
                (reminderInRange | recurringReminder | linkedDateInRange);
          })
          ..orderBy([
            (t) => OrderingTerm(expression: t.reminderAt),
            (t) => OrderingTerm(expression: t.linkedDate),
          ]))
        .watch();
  }

  Stream<NoteRow?> watchNoteById(String id) {
    return (select(notes)..where((t) => t.id.equals(id))).watch().map(
      (rows) => rows.isEmpty ? null : rows.single,
    );
  }

  /// Watches all non-archived notes linked to a specific calendar event (`linked_event_id`).
  Stream<List<NoteRow>> watchNotesForEvent(String eventId) {
    return (select(notes)
          ..where(
            (t) => t.isArchived.equals(false) & t.linkedEventId.equals(eventId),
          )
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.isPinned, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<NoteRow?> getNoteById(String id) {
    return (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<NoteRow>> getNotesWithReminders() {
    return (select(notes)
          ..where((t) => t.isArchived.equals(false) & t.reminderAt.isNotNull())
          ..orderBy([(t) => OrderingTerm(expression: t.reminderAt)]))
        .get();
  }

  Future<void> upsertNote(NotesCompanion entry) {
    return into(notes).insertOnConflictUpdate(entry);
  }

  Future<int> deleteNote(String id) {
    return (delete(notes)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Tag links
  // ---------------------------------------------------------------------------

  Stream<List<NoteTagRow>> watchTagsForNote(String noteId) {
    final query =
        select(noteTags).join([
            innerJoin(noteTagLinks, noteTagLinks.tagId.equalsExp(noteTags.id)),
          ])
          ..where(noteTagLinks.noteId.equals(noteId))
          ..orderBy([OrderingTerm(expression: noteTags.name)]);

    return query.watch().map(
      (rows) => rows.map((row) => row.readTable(noteTags)).toList(),
    );
  }

  Future<List<NoteTagLinkRow>> getTagLinksForNote(String noteId) {
    return (select(noteTagLinks)..where((t) => t.noteId.equals(noteId))).get();
  }

  Stream<List<NoteTagLinkRow>> watchAllTagLinks() {
    return select(noteTagLinks).watch();
  }

  Future<void> addTagToNote(String noteId, String tagId) {
    return into(noteTagLinks).insert(
      NoteTagLinksCompanion.insert(noteId: noteId, tagId: tagId),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<int> removeTagFromNote(String noteId, String tagId) {
    return (delete(
      noteTagLinks,
    )..where((t) => t.noteId.equals(noteId) & t.tagId.equals(tagId))).go();
  }

  Future<void> setTagsForNote(String noteId, List<String> tagIds) {
    return transaction(() async {
      await (delete(noteTagLinks)..where((t) => t.noteId.equals(noteId))).go();
      if (tagIds.isNotEmpty) {
        await batch((b) {
          b.insertAll(
            noteTagLinks,
            tagIds
                .map(
                  (tagId) => NoteTagLinksCompanion.insert(
                    noteId: noteId,
                    tagId: tagId,
                  ),
                )
                .toList(),
            mode: InsertMode.insertOrIgnore,
          );
        });
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Attachments
  // ---------------------------------------------------------------------------

  Stream<List<NoteAttachmentRow>> watchAttachmentsForNote(String noteId) {
    return (select(noteAttachments)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .watch();
  }

  Future<List<NoteAttachmentRow>> getAttachmentsForNote(String noteId) {
    return (select(noteAttachments)
          ..where((t) => t.noteId.equals(noteId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  Stream<List<NoteAttachmentRow>> watchAllAttachments() {
    return (select(noteAttachments)..orderBy([
          (t) => OrderingTerm(expression: t.noteId),
          (t) => OrderingTerm(expression: t.sortOrder),
        ]))
        .watch();
  }

  Future<NoteAttachmentRow?> getAttachmentById(String id) {
    return (select(
      noteAttachments,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> replaceAttachmentsForNote(
    String noteId,
    List<NoteAttachmentsCompanion> entries,
  ) {
    return transaction(() async {
      await (delete(
        noteAttachments,
      )..where((t) => t.noteId.equals(noteId))).go();
      if (entries.isNotEmpty) {
        await batch((b) {
          b.insertAll(noteAttachments, entries);
        });
      }
    });
  }

  Future<void> upsertAttachment(NoteAttachmentsCompanion entry) {
    return into(noteAttachments).insertOnConflictUpdate(entry);
  }

  Future<int> deleteAttachment(String id) {
    return (delete(noteAttachments)..where((t) => t.id.equals(id))).go();
  }
}
