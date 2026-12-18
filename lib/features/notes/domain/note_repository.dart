// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/notes/domain/note_models.dart';

/// Domain repository contract for Notes, Folders, Tags, Attachments, and Task conversion
/// (`08-SPEC-NOTES.md`).
abstract interface class NoteRepository {
  // ---------------------------------------------------------------------------
  // Folders
  // ---------------------------------------------------------------------------

  Stream<List<NoteFolder>> watchFolders();

  Future<List<NoteFolder>> getFolders();

  Future<NoteFolder> saveFolder(NoteFolder folder);

  /// Deletes a folder (`ON DELETE SET NULL` keeps notes intact without folder).
  Future<void> deleteFolder(String folderId);

  // ---------------------------------------------------------------------------
  // Tags
  // ---------------------------------------------------------------------------

  Stream<List<NoteTag>> watchTags();

  Future<List<NoteTag>> getTags();

  Future<NoteTag> saveTag(NoteTag tag);

  Future<void> deleteTag(String tagId);

  // ---------------------------------------------------------------------------
  // Notes
  // ---------------------------------------------------------------------------

  /// Watches all notes with their tags and attachments hydrated reactively.
  Stream<List<NoteItem>> watchAllNotes({bool includeArchived = false});

  /// Watches a single note by [noteId] with tags and attachments hydrated.
  Stream<NoteItem?> watchNoteById(String noteId);

  /// Loads a single note once with its tags and attachments.
  Future<NoteItem?> getNoteById(String noteId);

  /// Creates or updates a note (recomputing `content_json` and `plain_text`),
  /// synchronizing its tags and attachments.
  Future<NoteItem> saveNote(NoteItem note);

  /// Toggles the pinned status of [noteId].
  Future<void> togglePin(String noteId);

  /// Moves [noteId] to [folderId] (or `null` for no folder).
  Future<void> moveNoteToFolder(String noteId, String? folderId);

  /// Replaces the tags assigned to [noteId].
  Future<void> setNoteTags(String noteId, List<String> tagIds);

  /// Updates the accent color of [noteId] (or `null` for default surface).
  Future<void> setNoteColor(String noteId, int? colorHex);

  /// Sets or clears a reminder (`reminderAt`, `reminderRrule`, `showInCalendar`)
  /// on [noteId] and schedules/cancels the corresponding local notification.
  Future<NoteItem?> setNoteReminder(
    String noteId, {
    required DateTime? reminderAt,
    String? reminderRrule,
    required bool showInCalendar,
  });

  /// Links or unlinks [noteId] to a calendar event (`linkedEventId`) or date
  /// (`linkedDate`), optionally controlling [showInCalendar].
  Future<NoteItem?> setNoteCalendarLink(
    String noteId, {
    String? linkedEventId,
    DateTime? linkedDate,
    bool? showInCalendar,
  });

  /// Duplicates [noteId] (including content blocks and tags) into a new note.
  Future<NoteItem?> duplicateNote(String noteId);

  /// Deletes [noteId], cancels any scheduled notification, and returns a full
  /// snapshot so `Undo` can restore it via [restoreNote].
  Future<NoteItem?> deleteNote(String noteId);

  /// Restores a previously deleted note snapshot (including tags and attachments).
  Future<void> restoreNote(NoteItem snapshot);

  // ---------------------------------------------------------------------------
  // Attachments
  // ---------------------------------------------------------------------------

  /// Copies an image from [sourcePath] into managed local media storage and
  /// attaches it to [noteId].
  Future<NoteAttachment?> addAttachmentFromPath(
    String noteId,
    String sourcePath,
  );

  /// Detaches and removes an image attachment from DB and local storage.
  Future<void> removeAttachment(String attachmentId);

  // ---------------------------------------------------------------------------
  // Conversions
  // ---------------------------------------------------------------------------

  /// Converts a note (and any checklist items into subtasks) into a task in the
  /// To-Do module and returns the newly created task ID.
  Future<String?> convertNoteToTask(String noteId, {String? listId});
}
