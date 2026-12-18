// SPDX-License-Identifier: EUPL-1.2

import 'package:drift/drift.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';

/// Bidirectional mappers between Drift rows (`NoteFolderRow`, `NoteTagRow`,
/// `NoteAttachmentRow`, `NoteRow`) and pure domain models.
abstract final class NoteMappers {
  static NoteFolder folderFromRow(NoteFolderRow row) {
    return NoteFolder(
      id: row.id,
      name: row.name,
      colorHex: row.colorHex,
      sortOrder: row.sortOrder,
    );
  }

  static NoteFoldersCompanion folderToCompanion(NoteFolder folder) {
    return NoteFoldersCompanion(
      id: Value(folder.id),
      name: Value(folder.name),
      colorHex: Value(folder.colorHex),
      sortOrder: Value(folder.sortOrder),
    );
  }

  static NoteTag tagFromRow(NoteTagRow row) {
    return NoteTag(id: row.id, name: row.name, colorHex: row.colorHex);
  }

  static NoteTagsCompanion tagToCompanion(NoteTag tag) {
    return NoteTagsCompanion(
      id: Value(tag.id),
      name: Value(tag.name),
      colorHex: Value(tag.colorHex),
    );
  }

  static NoteAttachment attachmentFromRow(NoteAttachmentRow row) {
    return NoteAttachment(
      id: row.id,
      noteId: row.noteId,
      filePath: row.filePath,
      mimeType: row.mimeType,
      sortOrder: row.sortOrder,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
    );
  }

  static NoteAttachmentsCompanion attachmentToCompanion(
    NoteAttachment attachment,
  ) {
    return NoteAttachmentsCompanion(
      id: Value(attachment.id),
      noteId: Value(attachment.noteId),
      filePath: Value(attachment.filePath),
      mimeType: Value(attachment.mimeType),
      sortOrder: Value(attachment.sortOrder),
      createdAt: Value(attachment.createdAt.toUtc().millisecondsSinceEpoch),
    );
  }

  static NoteItem noteFromRow(
    NoteRow row, {
    List<NoteTag> tags = const <NoteTag>[],
    List<NoteAttachment> attachments = const <NoteAttachment>[],
  }) {
    final blocks = NoteDocumentCodec.decode(
      row.contentJson,
      fallbackPlainText: row.plainText,
    );
    return NoteItem(
      id: row.id,
      folderId: row.folderId,
      title: row.title,
      blocks: blocks,
      plainText: row.plainText,
      colorHex: row.colorHex,
      isPinned: row.isPinned,
      reminderAt: row.reminderAt != null
          ? DateTime.fromMillisecondsSinceEpoch(row.reminderAt!, isUtc: true)
          : null,
      reminderRrule: row.reminderRrule,
      showInCalendar: row.showInCalendar,
      notificationId: row.notificationId,
      linkedEventId: row.linkedEventId,
      linkedDate: row.linkedDate != null
          ? DateTime.fromMillisecondsSinceEpoch(row.linkedDate!, isUtc: true)
          : null,
      isArchived: row.isArchived,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.createdAt,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAt,
        isUtc: true,
      ),
      tags: tags,
      attachments: attachments,
    );
  }

  static NotesCompanion noteToCompanion(NoteItem note) {
    final contentJson = NoteDocumentCodec.encode(note.blocks);
    final plainText = NoteDocumentCodec.extractPlainText(note.blocks);
    return NotesCompanion(
      id: Value(note.id),
      folderId: Value(note.folderId),
      title: Value(note.title),
      contentJson: Value(contentJson),
      plainText: Value(plainText),
      colorHex: Value(note.colorHex),
      isPinned: Value(note.isPinned),
      reminderAt: Value(note.reminderAt?.toUtc().millisecondsSinceEpoch),
      reminderRrule: Value(note.reminderRrule),
      showInCalendar: Value(note.showInCalendar),
      notificationId: Value(note.notificationId),
      linkedEventId: Value(note.linkedEventId),
      linkedDate: Value(note.linkedDate?.toUtc().millisecondsSinceEpoch),
      isArchived: Value(note.isArchived),
      createdAt: Value(note.createdAt.toUtc().millisecondsSinceEpoch),
      updatedAt: Value(note.updatedAt.toUtc().millisecondsSinceEpoch),
    );
  }
}
