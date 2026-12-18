// SPDX-License-Identifier: EUPL-1.2

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';

part 'note_models.freezed.dart';

/// Folder organizing notes (`note_folders` table).
@freezed
abstract class NoteFolder with _$NoteFolder {
  const factory NoteFolder({
    required String id,
    required String name,
    required int colorHex,
    @Default(0) int sortOrder,
  }) = _NoteFolder;
}

/// Colored tag label applied to notes (`note_tags` table).
@freezed
abstract class NoteTag with _$NoteTag {
  const factory NoteTag({
    required String id,
    required String name,
    required int colorHex,
  }) = _NoteTag;
}

/// Locally stored image attachment linked to a [NoteItem] (`note_attachments` table).
@freezed
abstract class NoteAttachment with _$NoteAttachment {
  const factory NoteAttachment({
    required String id,
    required String noteId,
    required String filePath,
    required String mimeType,
    @Default(0) int sortOrder,
    required DateTime createdAt,
  }) = _NoteAttachment;
}

/// Rich structured note domain model (`notes` table + hydrated tags & attachments).
@freezed
abstract class NoteItem with _$NoteItem {
  const NoteItem._();

  const factory NoteItem({
    required String id,
    String? folderId,
    required String title,
    @Default(<NoteBlock>[]) List<NoteBlock> blocks,
    @Default('') String plainText,
    int? colorHex,
    @Default(false) bool isPinned,
    DateTime? reminderAt,
    String? reminderRrule,
    @Default(true) bool showInCalendar,
    int? notificationId,
    String? linkedEventId,
    DateTime? linkedDate,
    @Default(false) bool isArchived,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(<NoteTag>[]) List<NoteTag> tags,
    @Default(<NoteAttachment>[]) List<NoteAttachment> attachments,
  }) = _NoteItem;

  /// Whether this note defines a reminder timestamp.
  bool get hasReminder => reminderAt != null;

  /// Whether this note is linked to a calendar event or date.
  bool get isLinkedToCalendar =>
      (linkedEventId != null && linkedEventId!.isNotEmpty) ||
      linkedDate != null;

  /// Whether this note contains any checklist items.
  List<ChecklistItem> get checklistItems =>
      NoteDocumentCodec.extractChecklistItems(blocks);

  /// First image attachment (used for card thumbnail preview), if any.
  NoteAttachment? get firstAttachment =>
      attachments.isEmpty ? null : attachments.first;

  /// Whether this note has any user-authored title, content, or attachment.
  bool get hasContent =>
      title.trim().isNotEmpty ||
      plainText.trim().isNotEmpty ||
      attachments.isNotEmpty;
}
