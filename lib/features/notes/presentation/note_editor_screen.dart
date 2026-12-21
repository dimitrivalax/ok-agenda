// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/permissions/notification_permission_helper.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/event_detail_providers.dart';
import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/presentation/notes_controller.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_calendar_link_sheet.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_editor_toolbar.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_pickers.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_reminder_sheet.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';
import 'package:uuid/uuid.dart';

/// Structured rich note editor (`/notes/new` & `/notes/:id`, `08-SPEC-NOTES.md` section 2)
/// with 500ms debounced auto-save, typed `NoteBlock` editing, inline B/I/U spans,
/// headings, lists, interactive checklists, image gallery, Markdown export, and task conversion.
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({
    super.key,
    this.noteId,
    this.initialFolderId,
    this.linkedEventId,
  });

  /// `null` when creating a brand-new note via `/notes/new`.
  final String? noteId;
  final String? initialFolderId;
  final String? linkedEventId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  static const Uuid _uuid = Uuid();
  static const Duration _autoSaveDebounce = Duration(milliseconds: 500);

  late final String _effectiveNoteId;
  final TextEditingController _titleController = TextEditingController();
  final Map<String, TextEditingController> _blockControllers =
      <String, TextEditingController>{};

  List<NoteBlock> _blocks = <NoteBlock>[];
  List<NoteTag> _tags = const <NoteTag>[];
  List<NoteAttachment> _attachments = const <NoteAttachment>[];

  String? _folderId;
  int? _colorHex;
  bool _isPinned = false;
  DateTime? _reminderAt;
  String? _reminderRrule;
  bool _showInCalendar = true;
  int? _notificationId;
  String? _linkedEventId;
  DateTime? _linkedDate;
  DateTime? _createdAt;

  bool _isLoading = true;
  bool _notFound = false;
  bool _hasPersistedOnce = false;
  bool _isDeleted = false;
  int _activeBlockIndex = 0;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _effectiveNoteId = (widget.noteId != null && widget.noteId!.isNotEmpty)
        ? widget.noteId!
        : _uuid.v4();
    unawaited(_loadInitialNote());
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _titleController.dispose();
    for (final controller in _blockControllers.values) {
      controller.dispose();
    }
    _blockControllers.clear();
    super.dispose();
  }

  Future<void> _loadInitialNote() async {
    if (widget.noteId == null || widget.noteId!.isEmpty) {
      final nowUtc = ref.read(clockProvider).now().toUtc();
      final selectedFolder =
          widget.initialFolderId ??
          ref.read(notesControllerProvider).selectedFolderId;
      _createdAt = nowUtc;
      _folderId = selectedFolder;
      _linkedEventId = widget.linkedEventId;
      _blocks = <NoteBlock>[ParagraphBlock.plain(id: _uuid.v4())];
      _syncControllersFromBlocks();
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    final existing = await ref
        .read(noteRepositoryProvider)
        .getNoteById(_effectiveNoteId);
    if (!mounted) {
      return;
    }
    if (existing == null) {
      setState(() {
        _isLoading = false;
        _notFound = true;
      });
      return;
    }

    _hasPersistedOnce = true;
    _titleController.text = existing.title;
    _folderId = existing.folderId;
    _colorHex = existing.colorHex;
    _isPinned = existing.isPinned;
    _reminderAt = existing.reminderAt;
    _reminderRrule = existing.reminderRrule;
    _showInCalendar = existing.showInCalendar;
    _notificationId = existing.notificationId;
    _linkedEventId = existing.linkedEventId;
    _linkedDate = existing.linkedDate;
    _createdAt = existing.createdAt;
    _tags = List<NoteTag>.of(existing.tags);
    _attachments = List<NoteAttachment>.of(existing.attachments);
    _blocks = existing.blocks.isNotEmpty
        ? List<NoteBlock>.of(existing.blocks)
        : <NoteBlock>[ParagraphBlock.plain(id: _uuid.v4())];
    _syncControllersFromBlocks();
    setState(() => _isLoading = false);
  }

  void _syncControllersFromBlocks() {
    final activeKeys = <String>{};
    for (final block in _blocks) {
      switch (block) {
        case HeadingBlock():
          activeKeys.add(block.id);
          final ctrl = _blockControllers.putIfAbsent(
            block.id,
            () => TextEditingController(text: block.text),
          );
          if (ctrl.text != block.text) {
            ctrl.text = block.text;
          }
        case ParagraphBlock():
          activeKeys.add(block.id);
          final existing = _blockControllers[block.id];
          if (existing is _RichParagraphController) {
            existing.updateSpans(block.spans);
            if (existing.text != block.plainText) {
              existing.text = block.plainText;
            }
          } else {
            existing?.dispose();
            _blockControllers[block.id] = _RichParagraphController(
              spans: block.spans,
            );
          }
        case BulletListBlock():
          for (var i = 0; i < block.items.length; i++) {
            final key = '${block.id}:item:$i';
            activeKeys.add(key);
            final ctrl = _blockControllers.putIfAbsent(
              key,
              () => TextEditingController(text: block.items[i]),
            );
            if (ctrl.text != block.items[i]) {
              ctrl.text = block.items[i];
            }
          }
        case NumberedListBlock():
          for (var i = 0; i < block.items.length; i++) {
            final key = '${block.id}:item:$i';
            activeKeys.add(key);
            final ctrl = _blockControllers.putIfAbsent(
              key,
              () => TextEditingController(text: block.items[i]),
            );
            if (ctrl.text != block.items[i]) {
              ctrl.text = block.items[i];
            }
          }
        case ChecklistBlock():
          for (final item in block.items) {
            final key = '${block.id}:chk:${item.id}';
            activeKeys.add(key);
            final ctrl = _blockControllers.putIfAbsent(
              key,
              () => TextEditingController(text: item.text),
            );
            if (ctrl.text != item.text) {
              ctrl.text = item.text;
            }
          }
      }
    }

    final staleKeys = _blockControllers.keys
        .where((k) => !activeKeys.contains(k))
        .toList();
    for (final key in staleKeys) {
      _blockControllers.remove(key)?.dispose();
    }
  }

  NoteItem _buildCurrentNoteSnapshot() {
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final plainText = NoteDocumentCodec.extractPlainText(_blocks);
    return NoteItem(
      id: _effectiveNoteId,
      folderId: _folderId,
      title: _titleController.text.trim(),
      blocks: List<NoteBlock>.of(_blocks),
      plainText: plainText,
      colorHex: _colorHex,
      isPinned: _isPinned,
      reminderAt: _reminderAt,
      reminderRrule: _reminderRrule,
      showInCalendar: _showInCalendar,
      notificationId: _notificationId,
      linkedEventId: _linkedEventId,
      linkedDate: _linkedDate,
      createdAt: _createdAt ?? nowUtc,
      updatedAt: nowUtc,
      tags: List<NoteTag>.of(_tags),
      attachments: List<NoteAttachment>.of(_attachments),
    );
  }

  void _scheduleAutoSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(_autoSaveDebounce, () {
      unawaited(_persistNow());
    });
  }

  Future<NoteItem?> _persistNow({bool forceEvenIfEmpty = false}) async {
    _saveTimer?.cancel();
    if (_isLoading || _notFound || _isDeleted) {
      return null;
    }
    final snapshot = _buildCurrentNoteSnapshot();
    if (!forceEvenIfEmpty && !_hasPersistedOnce && !snapshot.hasContent) {
      return null;
    }
    final saved = await ref.read(noteRepositoryProvider).saveNote(snapshot);
    _hasPersistedOnce = true;
    _notificationId = saved.notificationId;
    return saved;
  }

  // ---------------------------------------------------------------------------
  // Block editing & formatting operations
  // ---------------------------------------------------------------------------

  NoteBlock? get _activeBlock {
    if (_blocks.isEmpty) {
      return null;
    }
    final idx = _activeBlockIndex.clamp(0, _blocks.length - 1);
    return _blocks[idx];
  }

  void _updateBlockAt(int index, NoteBlock updated) {
    setState(() {
      _blocks[index] = updated;
      _syncControllersFromBlocks();
    });
    _scheduleAutoSave();
  }

  void _handleParagraphTextChanged(int index, String newText) {
    final block = _blocks[index];
    if (block is! ParagraphBlock) {
      return;
    }
    final updatedSpans = _reconcileParagraphSpans(block.spans, newText);
    final updated = block.copyWith(spans: updatedSpans);
    _blocks[index] = updated;
    final ctrl = _blockControllers[block.id];
    if (ctrl is _RichParagraphController) {
      ctrl.updateSpans(updatedSpans);
    }
    _scheduleAutoSave();
  }

  List<TextSpanRun> _reconcileParagraphSpans(
    List<TextSpanRun> current,
    String newText,
  ) {
    if (current.isEmpty) {
      return <TextSpanRun>[TextSpanRun(text: newText)];
    }
    if (current.length == 1) {
      return <TextSpanRun>[current.first.copyWith(text: newText)];
    }
    final oldText = current.map((s) => s.text).join();
    if (oldText == newText) {
      return current;
    }
    // Preserve formatting on untouched prefix/suffix; inherit style at edit cursor.
    var prefix = 0;
    final minLen = oldText.length < newText.length
        ? oldText.length
        : newText.length;
    while (prefix < minLen &&
        oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }
    var suffix = 0;
    while (suffix < minLen - prefix &&
        oldText.codeUnitAt(oldText.length - 1 - suffix) ==
            newText.codeUnitAt(newText.length - 1 - suffix)) {
      suffix++;
    }

    final expanded = <_StyledChar>[];
    for (final run in current) {
      for (var i = 0; i < run.text.length; i++) {
        expanded.add(
          _StyledChar(
            char: run.text[i],
            bold: run.bold,
            italic: run.italic,
            underline: run.underline,
          ),
        );
      }
    }

    final template = prefix > 0
        ? expanded[prefix - 1]
        : (expanded.isNotEmpty ? expanded.first : const _StyledChar(char: ''));
    final insertedText = newText.substring(prefix, newText.length - suffix);
    final nextChars = <_StyledChar>[
      ...expanded.sublist(0, prefix),
      for (var i = 0; i < insertedText.length; i++)
        _StyledChar(
          char: insertedText[i],
          bold: template.bold,
          italic: template.italic,
          underline: template.underline,
        ),
      ...expanded.sublist(expanded.length - suffix),
    ];
    return _mergeStyledChars(nextChars);
  }

  void _toggleInlineStyle({
    bool bold = false,
    bool italic = false,
    bool underline = false,
  }) {
    if (_blocks.isEmpty) {
      return;
    }
    final idx = _activeBlockIndex.clamp(0, _blocks.length - 1);
    final block = _blocks[idx];

    ParagraphBlock paragraph;
    if (block is ParagraphBlock) {
      paragraph = block;
    } else if (block is HeadingBlock) {
      paragraph = ParagraphBlock.plain(id: block.id, text: block.text);
    } else {
      return;
    }

    final ctrl = _blockControllers[paragraph.id];
    final selection =
        ctrl?.selection ?? const TextSelection.collapsed(offset: 0);
    final text = paragraph.plainText;

    if (text.isEmpty) {
      final run = paragraph.spans.isNotEmpty
          ? paragraph.spans.first
          : const TextSpanRun(text: '');
      final nextRun = run.copyWith(
        bold: bold ? !run.bold : run.bold,
        italic: italic ? !run.italic : run.italic,
        underline: underline ? !run.underline : run.underline,
      );
      _updateBlockAt(idx, paragraph.copyWith(spans: <TextSpanRun>[nextRun]));
      return;
    }

    final hasRange =
        selection.isValid &&
        !selection.isCollapsed &&
        selection.start >= 0 &&
        selection.end <= text.length;
    final rangeStart = hasRange ? selection.start : 0;
    final rangeEnd = hasRange ? selection.end : text.length;

    final chars = <_StyledChar>[];
    for (final run in paragraph.spans) {
      for (var i = 0; i < run.text.length; i++) {
        chars.add(
          _StyledChar(
            char: run.text[i],
            bold: run.bold,
            italic: run.italic,
            underline: run.underline,
          ),
        );
      }
    }
    if (chars.length != text.length) {
      chars
        ..clear()
        ..addAll(
          List<_StyledChar>.generate(
            text.length,
            (i) => _StyledChar(char: text[i]),
          ),
        );
    }

    final slice = chars.sublist(rangeStart, rangeEnd);
    final nextBold = bold ? !slice.every((c) => c.bold) : null;
    final nextItalic = italic ? !slice.every((c) => c.italic) : null;
    final nextUnderline = underline ? !slice.every((c) => c.underline) : null;

    for (var i = rangeStart; i < rangeEnd; i++) {
      final c = chars[i];
      chars[i] = _StyledChar(
        char: c.char,
        bold: nextBold ?? c.bold,
        italic: nextItalic ?? c.italic,
        underline: nextUnderline ?? c.underline,
      );
    }

    _updateBlockAt(idx, paragraph.copyWith(spans: _mergeStyledChars(chars)));
  }

  List<TextSpanRun> _mergeStyledChars(List<_StyledChar> chars) {
    if (chars.isEmpty) {
      return const <TextSpanRun>[TextSpanRun(text: '')];
    }
    final runs = <TextSpanRun>[];
    var current = chars.first;
    final buffer = StringBuffer(current.char);
    for (var i = 1; i < chars.length; i++) {
      final c = chars[i];
      if (c.bold == current.bold &&
          c.italic == current.italic &&
          c.underline == current.underline) {
        buffer.write(c.char);
      } else {
        runs.add(
          TextSpanRun(
            text: buffer.toString(),
            bold: current.bold,
            italic: current.italic,
            underline: current.underline,
          ),
        );
        current = c;
        buffer
          ..clear()
          ..write(c.char);
      }
    }
    runs.add(
      TextSpanRun(
        text: buffer.toString(),
        bold: current.bold,
        italic: current.italic,
        underline: current.underline,
      ),
    );
    return runs;
  }

  void _toggleHeading(int level) {
    if (_blocks.isEmpty) {
      return;
    }
    final idx = _activeBlockIndex.clamp(0, _blocks.length - 1);
    final current = _blocks[idx];
    if (current is HeadingBlock && current.level == level) {
      _updateBlockAt(
        idx,
        ParagraphBlock.plain(id: current.id, text: current.text),
      );
      return;
    }
    if (current is HeadingBlock) {
      _updateBlockAt(idx, current.copyWith(level: level));
      return;
    }
    if (current is ParagraphBlock) {
      _updateBlockAt(
        idx,
        HeadingBlock(id: current.id, level: level, text: current.plainText),
      );
      return;
    }
    setState(() {
      final insertIdx = idx + 1;
      _blocks.insert(
        insertIdx,
        HeadingBlock(id: _uuid.v4(), level: level, text: ''),
      );
      _activeBlockIndex = insertIdx;
      _syncControllersFromBlocks();
    });
    _scheduleAutoSave();
  }

  void _insertOrConvertBlock(NoteBlock Function(String id) builder) {
    setState(() {
      final idx = _activeBlockIndex.clamp(
        0,
        _blocks.isEmpty ? 0 : _blocks.length - 1,
      );
      if (_blocks.isNotEmpty) {
        final current = _blocks[idx];
        if (current is ParagraphBlock && current.plainText.trim().isEmpty) {
          _blocks[idx] = builder(current.id);
          _syncControllersFromBlocks();
          return;
        }
        final insertIdx = idx + 1;
        _blocks.insert(insertIdx, builder(_uuid.v4()));
        _activeBlockIndex = insertIdx;
      } else {
        _blocks.add(builder(_uuid.v4()));
        _activeBlockIndex = 0;
      }
      _syncControllersFromBlocks();
    });
    _scheduleAutoSave();
  }

  void _insertChecklist() {
    _insertOrConvertBlock(
      (id) => ChecklistBlock(
        id: id,
        items: <ChecklistItem>[ChecklistItem(id: _uuid.v4(), text: '')],
      ),
    );
  }

  void _insertBulletList() {
    _insertOrConvertBlock(
      (id) => BulletListBlock(id: id, items: const <String>['']),
    );
  }

  void _insertNumberedList() {
    _insertOrConvertBlock(
      (id) => NumberedListBlock(id: id, items: const <String>['']),
    );
  }

  void _removeBlockAt(int index) {
    setState(() {
      _blocks.removeAt(index);
      if (_blocks.isEmpty) {
        _blocks.add(ParagraphBlock.plain(id: _uuid.v4()));
      }
      _activeBlockIndex = _activeBlockIndex.clamp(0, _blocks.length - 1);
      _syncControllersFromBlocks();
    });
    _scheduleAutoSave();
  }

  // ---------------------------------------------------------------------------
  // Metadata, attachments, and AppBar actions
  // ---------------------------------------------------------------------------

  Future<void> _togglePin() async {
    setState(() => _isPinned = !_isPinned);
    await _persistNow(forceEvenIfEmpty: true);
  }

  Future<void> _openReminderSheet() async {
    final result = await showNoteReminderSheet(
      context,
      now: ref.read(clockProvider).now(),
      initialReminderAt: _reminderAt,
      initialRrule: _reminderRrule,
      initialShowInCalendar: _showInCalendar,
    );
    if (result == null || !mounted) {
      return;
    }
    if (!result.isDeleted && result.reminderAt != null) {
      await ensureNotificationPermissionForReminder(context, ref);
      if (!mounted) {
        return;
      }
    }
    setState(() {
      _reminderAt = result.isDeleted ? null : result.reminderAt;
      _reminderRrule = result.isDeleted ? null : result.reminderRrule;
      _showInCalendar = result.showInCalendar;
    });
    await _persistNow(forceEvenIfEmpty: true);
    if (mounted) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.isDeleted
                  ? l10n.noteReminderDeletedMessage
                  : l10n.noteReminderSavedMessage,
            ),
          ),
        );
    }
  }

  Future<void> _openCalendarLinkSheet() async {
    final result = await showNoteCalendarLinkSheet(
      context,
      now: ref.read(clockProvider).now(),
      initialLinkedEventId: _linkedEventId,
      initialLinkedDate: _linkedDate,
      initialShowInCalendar: _showInCalendar,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _linkedEventId = result.isRemoved ? null : result.linkedEventId;
      _linkedDate = result.isRemoved ? null : result.linkedDate;
      _showInCalendar = result.showInCalendar;
    });
    await _persistNow(forceEvenIfEmpty: true);
    if (mounted) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.isRemoved
                  ? l10n.noteLinkRemovedMessage
                  : l10n.noteLinkSavedMessage,
            ),
          ),
        );
    }
  }

  Future<void> _pickFolder() async {
    final folders =
        ref.read(noteFoldersProvider).asData?.value ?? const <NoteFolder>[];
    final picked = await showMoveNoteFolderSheet(
      context,
      folders: folders,
      selectedFolderId: _folderId,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _folderId = picked == kNoNoteFolderSentinel ? null : picked;
    });
    await _persistNow(forceEvenIfEmpty: true);
  }

  Future<void> _pickTags() async {
    final pickedIds = await showSelectNoteTagsSheet(
      context,
      initialSelectedIds: _tags.map((t) => t.id).toSet(),
    );
    if (pickedIds == null || !mounted) {
      return;
    }
    final allTags = await ref.read(noteRepositoryProvider).getTags();
    final byId = <String, NoteTag>{for (final t in allTags) t.id: t};
    setState(() {
      _tags = <NoteTag>[
        for (final id in pickedIds)
          if (byId.containsKey(id)) byId[id]!,
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    });
    await _persistNow(forceEvenIfEmpty: true);
  }

  Future<void> _pickColor() async {
    final picked = await showNoteColorPickerSheet(
      context,
      selectedColorHex: _colorHex,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _colorHex = picked == kResetNoteColorSentinel ? null : picked;
    });
    await _persistNow(forceEvenIfEmpty: true);
  }

  Future<void> _addImageAttachment() async {
    final l10n = context.l10n;
    final colors = context.okColors;
    final source = await showModalBottomSheet<MediaPickSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const OkSheetHandle(),
            ListTile(
              key: const ValueKey<String>('note_media_gallery'),
              leading: Icon(
                Icons.photo_library_outlined,
                color: colors.textPrimary,
              ),
              title: Text(l10n.mediaSourceGallery),
              onTap: () =>
                  Navigator.of(sheetContext).pop(MediaPickSource.gallery),
            ),
            ListTile(
              key: const ValueKey<String>('note_media_camera'),
              leading: Icon(
                Icons.photo_camera_outlined,
                color: colors.textPrimary,
              ),
              title: Text(l10n.mediaSourceCamera),
              onTap: () =>
                  Navigator.of(sheetContext).pop(MediaPickSource.camera),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (source == null || !mounted) {
      return;
    }
    final pickedPath = await ref
        .read(imagePickerGatewayProvider)
        .pickImage(source);
    if (pickedPath == null || pickedPath.trim().isEmpty || !mounted) {
      return;
    }

    await _persistNow(forceEvenIfEmpty: true);
    final attachment = await ref
        .read(noteRepositoryProvider)
        .addAttachmentFromPath(_effectiveNoteId, pickedPath);
    if (attachment != null && mounted) {
      setState(() {
        _attachments = <NoteAttachment>[..._attachments, attachment];
      });
    }
  }

  Future<void> _removeAttachment(NoteAttachment attachment) async {
    await ref.read(noteRepositoryProvider).removeAttachment(attachment.id);
    if (mounted) {
      setState(() {
        _attachments = _attachments
            .where((a) => a.id != attachment.id)
            .toList();
      });
    }
  }

  void _openImageViewer(String filePath) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: <Widget>[
            Center(
              child: InteractiveViewer(
                child: Image.file(
                  File(filePath),
                  errorBuilder: (_, _, _) => Center(
                    child: Text(
                      context.l10n.eventImageLoadError,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  tooltip: context.l10n.actionClose,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _convertToTask() async {
    await _persistNow(forceEvenIfEmpty: true);
    final taskId = await ref
        .read(noteRepositoryProvider)
        .convertNoteToTask(_effectiveNoteId);
    if (!mounted || taskId == null) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.noteConvertedToTaskMessage)),
    );
    await context.push('/tasks/${Uri.encodeComponent(taskId)}');
  }

  Future<void> _openExportSheet() async {
    final snapshot = _buildCurrentNoteSnapshot();
    final markdown = NoteDocumentCodec.toMarkdown(
      title: snapshot.title,
      blocks: snapshot.blocks,
    );
    final plainText = snapshot.title.isNotEmpty
        ? (snapshot.plainText.isNotEmpty
              ? '${snapshot.title}\n\n${snapshot.plainText}'
              : snapshot.title)
        : snapshot.plainText;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.okColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) =>
          _NoteExportSheet(markdown: markdown, plainText: plainText),
    );
  }

  Future<void> _deleteNote() async {
    _saveTimer?.cancel();
    _isDeleted = true;
    if (_hasPersistedOnce) {
      await ref.read(noteRepositoryProvider).deleteNote(_effectiveNoteId);
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.noteDeletedSnackbar)));
      context.pop();
    }
  }

  Future<void> _handleOverflowAction(String action) async {
    switch (action) {
      case 'link_calendar':
        await _openCalendarLinkSheet();
      case 'folder':
        await _pickFolder();
      case 'tags':
        await _pickTags();
      case 'color':
        await _pickColor();
      case 'convert_task':
        await _convertToTask();
      case 'export':
        await _openExportSheet();
      case 'delete':
        await _deleteNote();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final folders =
        ref.watch(noteFoldersProvider).asData?.value ?? const <NoteFolder>[];

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(backgroundColor: colors.background, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_notFound) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(backgroundColor: colors.background, elevation: 0),
        body: Center(
          child: Text(l10n.noteNotFound, style: AppTypography.body(colors)),
        ),
      );
    }

    NoteFolder? currentFolder;
    if (_folderId != null) {
      for (final f in folders) {
        if (f.id == _folderId) {
          currentFolder = f;
          break;
        }
      }
    }

    final accent = _colorHex != null ? Color(_colorHex!) : null;
    final bgColor = accent != null
        ? Color.alphaBlend(accent.withValues(alpha: 0.06), colors.background)
        : colors.background;

    final active = _activeBlock;
    final isBold = active is ParagraphBlock && active.isBold;
    final isItalic = active is ParagraphBlock && active.isItalic;
    final isUnderline = active is ParagraphBlock && active.isUnderline;
    final activeHeadingLevel = active is HeadingBlock ? active.level : null;
    final isChecklistActive = active is ChecklistBlock;
    final isBulletActive = active is BulletListBlock;
    final isNumberedActive = active is NumberedListBlock;

    final hasMetadataChips =
        currentFolder != null ||
        _reminderAt != null ||
        (_linkedEventId != null && _linkedEventId!.isNotEmpty) ||
        _linkedDate != null ||
        _tags.isNotEmpty;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        unawaited(_persistNow());
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          actions: <Widget>[
            IconButton(
              key: const ValueKey<String>('note_pin_button'),
              tooltip: _isPinned ? l10n.noteUnpinAction : l10n.notePinAction,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: _togglePin,
              icon: Icon(
                _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: _isPinned ? colors.brandPrimary : colors.textPrimary,
              ),
            ),
            IconButton(
              key: const ValueKey<String>('note_reminder_button'),
              tooltip: l10n.noteReminderAction,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: _openReminderSheet,
              icon: Icon(
                Icons.notifications_active_outlined,
                color: _reminderAt != null
                    ? colors.brandPrimary
                    : colors.textPrimary,
              ),
            ),
            PopupMenuButton<String>(
              key: const ValueKey<String>('note_editor_more_button'),
              tooltip: l10n.actionMore,
              onSelected: _handleOverflowAction,
              itemBuilder: (menuContext) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_link_calendar'),
                  value: 'link_calendar',
                  child: Text(l10n.noteLinkCalendarAction),
                ),
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_folder'),
                  value: 'folder',
                  child: Text(l10n.noteChangeFolder),
                ),
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_tags'),
                  value: 'tags',
                  child: Text(l10n.notesManageTags),
                ),
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_color'),
                  value: 'color',
                  child: Text(l10n.noteColorAction),
                ),
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_convert_task'),
                  value: 'convert_task',
                  child: Text(l10n.noteConvertToTask),
                ),
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_export'),
                  value: 'export',
                  child: Text(l10n.noteExportAction),
                ),
                PopupMenuItem<String>(
                  key: const ValueKey<String>('note_editor_menu_delete'),
                  value: 'delete',
                  child: Text(
                    l10n.actionDelete,
                    style: TextStyle(color: colors.danger),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                key: const ValueKey<String>('note_editor_scroll'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                children: <Widget>[
                  TextField(
                    key: const ValueKey<String>('note_title_input'),
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: null,
                    onChanged: (_) => _scheduleAutoSave(),
                    style: AppTypography.cardTitle(colors)
                        .copyWith(fontSize: 20, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: l10n.noteTitleHint,
                      hintStyle: AppTypography.cardTitle(colors).copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: colors.textTertiary,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                  if (hasMetadataChips) ...<Widget>[
                    const SizedBox(height: 6),
                    _NoteMetadataChipsBar(
                      folder: currentFolder,
                      reminderAt: _reminderAt,
                      showInCalendar: _showInCalendar,
                      linkedEventId: _linkedEventId,
                      linkedDate: _linkedDate,
                      tags: _tags,
                      locale: locale,
                      onTapFolder: _pickFolder,
                      onTapReminder: _openReminderSheet,
                      onTapTags: _pickTags,
                      onTapLinkedEvent: () {
                        if (_linkedEventId != null &&
                            _linkedEventId!.isNotEmpty) {
                          context.push(
                            '/calendar/event/${Uri.encodeComponent(_linkedEventId!)}',
                          );
                        } else {
                          unawaited(_openCalendarLinkSheet());
                        }
                      },
                    ),
                  ],
                  if (_attachments.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    _NoteAttachmentsGallery(
                      attachments: _attachments,
                      onTapImage: _openImageViewer,
                      onRemove: _removeAttachment,
                    ),
                  ],
                  const SizedBox(height: 8),
                  for (var i = 0; i < _blocks.length; i++)
                    _NoteBlockEditorItem(
                      block: _blocks[i],
                      index: i,
                      isPrimaryBody: i == 0,
                      controllers: _blockControllers,
                      onFocus: () {
                        if (_activeBlockIndex != i) {
                          setState(() => _activeBlockIndex = i);
                        }
                      },
                      onParagraphChanged: (text) =>
                          _handleParagraphTextChanged(i, text),
                      onHeadingChanged: (text) {
                        final b = _blocks[i];
                        if (b is HeadingBlock) {
                          _blocks[i] = b.copyWith(text: text);
                          _scheduleAutoSave();
                        }
                      },
                      onBulletChanged: (items) {
                        final b = _blocks[i];
                        if (b is BulletListBlock) {
                          _updateBlockAt(i, b.copyWith(items: items));
                        }
                      },
                      onNumberedChanged: (items) {
                        final b = _blocks[i];
                        if (b is NumberedListBlock) {
                          _updateBlockAt(i, b.copyWith(items: items));
                        }
                      },
                      onChecklistChanged:
                          (items, {bool saveImmediately = false}) {
                            final b = _blocks[i];
                            if (b is ChecklistBlock) {
                              setState(() {
                                _blocks[i] = b.copyWith(items: items);
                                _syncControllersFromBlocks();
                              });
                              if (saveImmediately) {
                                unawaited(_persistNow());
                              } else {
                                _scheduleAutoSave();
                              }
                            }
                          },
                      onRemoveBlock: _blocks.length > 1
                          ? () => _removeBlockAt(i)
                          : null,
                      newIdFactory: _uuid.v4,
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: NoteEditorToolbar(
                isBold: isBold,
                isItalic: isItalic,
                isUnderline: isUnderline,
                activeHeadingLevel: activeHeadingLevel,
                isChecklistActive: isChecklistActive,
                isBulletActive: isBulletActive,
                isNumberedActive: isNumberedActive,
                onToggleBold: () => _toggleInlineStyle(bold: true),
                onToggleItalic: () => _toggleInlineStyle(italic: true),
                onToggleUnderline: () => _toggleInlineStyle(underline: true),
                onToggleHeading1: () => _toggleHeading(1),
                onToggleHeading2: () => _toggleHeading(2),
                onInsertChecklist: _insertChecklist,
                onInsertBulletList: _insertBulletList,
                onInsertNumberedList: _insertNumberedList,
                onAddImage: _addImageAttachment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _StyledChar {
  const _StyledChar({
    required this.char,
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });

  final String char;
  final bool bold;
  final bool italic;
  final bool underline;
}

class _RichParagraphController extends TextEditingController {
  _RichParagraphController({required List<TextSpanRun> spans})
    : _spans = List<TextSpanRun>.of(spans),
      super(text: spans.map((s) => s.text).join());

  List<TextSpanRun> _spans;

  void updateSpans(List<TextSpanRun> spans) {
    _spans = List<TextSpanRun>.of(spans);
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    final combined = _spans.map((s) => s.text).join();
    if (_spans.isEmpty || combined != text) {
      return TextSpan(text: text, style: base);
    }
    return TextSpan(
      style: base,
      children: _spans.map((run) {
        return TextSpan(
          text: run.text,
          style: base.copyWith(
            fontWeight: run.bold ? FontWeight.w700 : base.fontWeight,
            fontStyle: run.italic ? FontStyle.italic : base.fontStyle,
            decoration: run.underline
                ? TextDecoration.underline
                : base.decoration,
          ),
        );
      }).toList(),
    );
  }
}

class _NoteMetadataChipsBar extends ConsumerWidget {
  const _NoteMetadataChipsBar({
    required this.folder,
    required this.reminderAt,
    required this.showInCalendar,
    required this.linkedEventId,
    required this.linkedDate,
    required this.tags,
    required this.locale,
    required this.onTapFolder,
    required this.onTapReminder,
    required this.onTapTags,
    required this.onTapLinkedEvent,
  });

  final NoteFolder? folder;
  final DateTime? reminderAt;
  final bool showInCalendar;
  final String? linkedEventId;
  final DateTime? linkedDate;
  final List<NoteTag> tags;
  final Locale locale;
  final VoidCallback onTapFolder;
  final VoidCallback onTapReminder;
  final VoidCallback onTapTags;
  final VoidCallback onTapLinkedEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final linkedEvent = (linkedEventId != null && linkedEventId!.isNotEmpty)
        ? ref.watch(eventDetailProvider(linkedEventId!)).asData?.value
        : null;
    final linkedLabel = linkedEvent != null
        ? (linkedEvent.emoji != null && linkedEvent.emoji!.isNotEmpty
              ? '${linkedEvent.emoji} ${linkedEvent.title}'
              : linkedEvent.title)
        : (linkedDate != null
              ? CalendarDateUtils.formatLongDate(linkedDate!.toLocal(), locale)
              : l10n.noteLinkedCalendarBadge);

    final reminderLabel = reminderAt != null
        ? '${DateFormat('d MMM', locale.toLanguageTag()).format(reminderAt!.toLocal())} · ${CalendarDateUtils.formatTime(reminderAt!.toLocal())}${showInCalendar ? ' · ${l10n.noteShownInCalendarShort}' : ''}'
        : null;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: <Widget>[
        if (folder != null)
          ActionChip(
            key: const ValueKey<String>('note_meta_folder_chip'),
            avatar: Icon(
              Icons.folder_outlined,
              size: 16,
              color: Color(folder!.colorHex),
            ),
            label: Text(folder!.name, style: AppTypography.caption(colors)),
            backgroundColor: colors.surface,
            side: BorderSide(color: colors.divider),
            onPressed: onTapFolder,
          ),
        if (reminderLabel != null)
          ActionChip(
            key: const ValueKey<String>('note_meta_reminder_chip'),
            avatar: Icon(
              Icons.notifications_active_outlined,
              size: 16,
              color: colors.brandPrimary,
            ),
            label: Text(
              reminderLabel,
              style: AppTypography.caption(colors)
                  .copyWith(color: colors.brandPrimary),
            ),
            backgroundColor: colors.brandPrimaryContainer,
            side: BorderSide.none,
            onPressed: onTapReminder,
          ),
        if ((linkedEventId != null && linkedEventId!.isNotEmpty) ||
            linkedDate != null)
          ActionChip(
            key: const ValueKey<String>('note_meta_linked_chip'),
            avatar: Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: colors.textSecondary,
            ),
            label: Text(linkedLabel, style: AppTypography.caption(colors)),
            backgroundColor: colors.surface,
            side: BorderSide(color: colors.divider),
            onPressed: onTapLinkedEvent,
          ),
        for (final tag in tags)
          ActionChip(
            key: ValueKey<String>('note_meta_tag_${tag.id}'),
            avatar: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: Color(tag.colorHex),
                shape: BoxShape.circle,
              ),
            ),
            label: Text(
              tag.name,
              style: AppTypography.caption(colors)
                  .copyWith(color: Color(tag.colorHex)),
            ),
            backgroundColor: Color(tag.colorHex).withValues(alpha: 0.12),
            side: BorderSide.none,
            onPressed: onTapTags,
          ),
      ],
    );
  }
}

class _NoteAttachmentsGallery extends StatelessWidget {
  const _NoteAttachmentsGallery({
    required this.attachments,
    required this.onTapImage,
    required this.onRemove,
  });

  final List<NoteAttachment> attachments;
  final ValueChanged<String> onTapImage;
  final ValueChanged<NoteAttachment> onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final attachment = attachments[index];
          return Stack(
            children: <Widget>[
              GestureDetector(
                key: ValueKey<String>('note_attachment_thumb_${attachment.id}'),
                onTap: () => onTapImage(attachment.filePath),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Image.file(
                      File(attachment.filePath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: colors.surfaceVariant,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: colors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Semantics(
                  button: true,
                  label: l10n.eventRemoveImage,
                  child: GestureDetector(
                    key: ValueKey<String>(
                      'note_attachment_remove_${attachment.id}',
                    ),
                    onTap: () => onRemove(attachment),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NoteBlockEditorItem extends StatelessWidget {
  const _NoteBlockEditorItem({
    required this.block,
    required this.index,
    required this.isPrimaryBody,
    required this.controllers,
    required this.onFocus,
    required this.onParagraphChanged,
    required this.onHeadingChanged,
    required this.onBulletChanged,
    required this.onNumberedChanged,
    required this.onChecklistChanged,
    required this.onRemoveBlock,
    required this.newIdFactory,
  });

  final NoteBlock block;
  final int index;
  final bool isPrimaryBody;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onFocus;
  final ValueChanged<String> onParagraphChanged;
  final ValueChanged<String> onHeadingChanged;
  final ValueChanged<List<String>> onBulletChanged;
  final ValueChanged<List<String>> onNumberedChanged;
  final void Function(List<ChecklistItem> items, {bool saveImmediately})
  onChecklistChanged;
  final VoidCallback? onRemoveBlock;
  final String Function() newIdFactory;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return switch (block) {
      HeadingBlock(:final id, :final level) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Focus(
          onFocusChange: (focused) {
            if (focused) {
              onFocus();
            }
          },
          child: TextField(
            key: isPrimaryBody
                ? const ValueKey<String>('note_body_input')
                : ValueKey<String>('note_block_$id'),
            controller: controllers[id],
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
            onTap: onFocus,
            onChanged: onHeadingChanged,
            style: TextStyle(
              fontSize: level == 1 ? 20 : 17,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: l10n.noteHeadingHint,
              hintStyle: TextStyle(
                fontSize: level == 1 ? 20 : 17,
                fontWeight: FontWeight.w700,
                color: colors.textTertiary,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
            ),
          ),
        ),
      ),
      ParagraphBlock(:final id) => Focus(
        onFocusChange: (focused) {
          if (focused) {
            onFocus();
          }
        },
        child: TextField(
          key: isPrimaryBody
              ? const ValueKey<String>('note_body_input')
              : ValueKey<String>('note_block_$id'),
          controller: controllers[id],
          textCapitalization: TextCapitalization.sentences,
          maxLines: null,
          minLines: isPrimaryBody ? 3 : 1,
          onTap: onFocus,
          onChanged: onParagraphChanged,
          style: AppTypography.body(colors).copyWith(height: 1.45),
          decoration: InputDecoration(
            hintText: isPrimaryBody ? l10n.noteBodyHint : null,
            hintStyle: AppTypography.body(colors)
                .copyWith(color: colors.textTertiary),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
          ),
        ),
      ),
      BulletListBlock(:final id, :final items) => _StringListBlockEditor(
        blockId: id,
        items: items,
        numbered: false,
        isPrimaryBody: isPrimaryBody,
        controllers: controllers,
        onFocus: onFocus,
        onChanged: onBulletChanged,
        onRemoveBlock: onRemoveBlock,
      ),
      NumberedListBlock(:final id, :final items) => _StringListBlockEditor(
        blockId: id,
        items: items,
        numbered: true,
        isPrimaryBody: isPrimaryBody,
        controllers: controllers,
        onFocus: onFocus,
        onChanged: onNumberedChanged,
        onRemoveBlock: onRemoveBlock,
      ),
      ChecklistBlock(:final id, :final items) => _ChecklistBlockEditor(
        blockId: id,
        items: items,
        isPrimaryBody: isPrimaryBody,
        controllers: controllers,
        onFocus: onFocus,
        onChanged: onChecklistChanged,
        onRemoveBlock: onRemoveBlock,
        newIdFactory: newIdFactory,
      ),
    };
  }
}

class _StringListBlockEditor extends StatelessWidget {
  const _StringListBlockEditor({
    required this.blockId,
    required this.items,
    required this.numbered,
    required this.isPrimaryBody,
    required this.controllers,
    required this.onFocus,
    required this.onChanged,
    required this.onRemoveBlock,
  });

  final String blockId;
  final List<String> items;
  final bool numbered;
  final bool isPrimaryBody;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onFocus;
  final ValueChanged<List<String>> onChanged;
  final VoidCallback? onRemoveBlock;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < items.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 24,
                  child: Text(
                    numbered ? '${i + 1}.' : '•',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(colors).copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.brandPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    key: (isPrimaryBody && i == 0)
                        ? const ValueKey<String>('note_body_input')
                        : ValueKey<String>('note_list_${blockId}_$i'),
                    controller: controllers['$blockId:item:$i'],
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onTap: onFocus,
                    onChanged: (value) {
                      final next = List<String>.of(items);
                      next[i] = value;
                      onChanged(next);
                    },
                    onSubmitted: (_) {
                      final next = List<String>.of(items)..insert(i + 1, '');
                      onChanged(next);
                    },
                    style: AppTypography.body(colors),
                    decoration: InputDecoration(
                      hintText: l10n.noteListItemHint,
                      hintStyle: AppTypography.body(colors)
                          .copyWith(color: colors.textTertiary),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.actionDelete,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () {
                    if (items.length <= 1) {
                      onRemoveBlock?.call();
                    } else {
                      final next = List<String>.of(items)..removeAt(i);
                      onChanged(next);
                    }
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => onChanged(<String>[...items, '']),
              icon: Icon(
                Icons.add_rounded,
                size: 18,
                color: colors.brandPrimary,
              ),
              label: Text(
                l10n.noteAddChecklistItem,
                style: TextStyle(color: colors.brandPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistBlockEditor extends StatelessWidget {
  const _ChecklistBlockEditor({
    required this.blockId,
    required this.items,
    required this.isPrimaryBody,
    required this.controllers,
    required this.onFocus,
    required this.onChanged,
    required this.onRemoveBlock,
    required this.newIdFactory,
  });

  final String blockId;
  final List<ChecklistItem> items;
  final bool isPrimaryBody;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onFocus;
  final void Function(List<ChecklistItem> items, {bool saveImmediately})
  onChanged;
  final VoidCallback? onRemoveBlock;
  final String Function() newIdFactory;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < items.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                IconButton(
                  key: ValueKey<String>(
                    'note_checklist_checkbox_${items[i].id}',
                  ),
                  tooltip: items[i].isChecked
                      ? l10n.taskMarkIncomplete
                      : l10n.taskMarkCompleted,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () {
                    final next = List<ChecklistItem>.of(items);
                    next[i] = next[i].copyWith(isChecked: !next[i].isChecked);
                    onChanged(next, saveImmediately: true);
                  },
                  icon: Icon(
                    items[i].isChecked
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 22,
                    color: items[i].isChecked
                        ? colors.success
                        : colors.textSecondary,
                  ),
                ),
                Expanded(
                  child: TextField(
                    key: (isPrimaryBody && i == 0)
                        ? const ValueKey<String>('note_body_input')
                        : ValueKey<String>(
                            'note_checklist_input_${items[i].id}',
                          ),
                    controller: controllers['$blockId:chk:${items[i].id}'],
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onTap: onFocus,
                    onChanged: (value) {
                      final next = List<ChecklistItem>.of(items);
                      next[i] = next[i].copyWith(text: value);
                      onChanged(next);
                    },
                    onSubmitted: (_) {
                      final next = List<ChecklistItem>.of(items)
                        ..insert(
                          i + 1,
                          ChecklistItem(id: newIdFactory(), text: ''),
                        );
                      onChanged(next);
                    },
                    style: AppTypography.body(colors).copyWith(
                      color: items[i].isChecked
                          ? colors.textSecondary
                          : colors.textPrimary,
                      decoration: items[i].isChecked
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.noteChecklistItemHint,
                      hintStyle: AppTypography.body(colors)
                          .copyWith(color: colors.textTertiary),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                IconButton(
                  key: ValueKey<String>('note_checklist_remove_${items[i].id}'),
                  tooltip: l10n.actionDelete,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () {
                    if (items.length <= 1) {
                      onRemoveBlock?.call();
                    } else {
                      final next = List<ChecklistItem>.of(items)..removeAt(i);
                      onChanged(next, saveImmediately: true);
                    }
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: ValueKey<String>('note_checklist_add_$blockId'),
              onPressed: () {
                onChanged(<ChecklistItem>[
                  ...items,
                  ChecklistItem(id: newIdFactory(), text: ''),
                ]);
              },
              icon: Icon(
                Icons.add_rounded,
                size: 18,
                color: colors.brandPrimary,
              ),
              label: Text(
                l10n.noteAddChecklistItem,
                style: TextStyle(color: colors.brandPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteExportSheet extends StatelessWidget {
  const _NoteExportSheet({required this.markdown, required this.plainText});

  final String markdown;
  final String plainText;

  Future<void> _copyAndClose(BuildContext context, String content) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.noteCopiedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const OkSheetHandle(),
            Text(l10n.noteExportTitle, style: AppTypography.cardTitle(colors)),
            const SizedBox(height: AppSpacing.sm),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  markdown.isEmpty ? plainText : markdown,
                  style: AppTypography.body(colors)
                      .copyWith(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              key: const ValueKey<String>('note_export_copy_markdown'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.brandPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              onPressed: () => _copyAndClose(context, markdown),
              icon: const Icon(Icons.code_rounded, size: 18),
              label: Text(l10n.noteExportMarkdown),
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              key: const ValueKey<String>('note_export_copy_plain'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              onPressed: () => _copyAndClose(context, plainText),
              icon: const Icon(Icons.notes_rounded, size: 18),
              label: Text(l10n.noteExportPlainText),
            ),
          ],
        ),
      ),
    );
  }
}
