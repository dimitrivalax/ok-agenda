// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/presentation/notes_controller.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Sentinel returned by [showMoveNoteFolderSheet] when clearing a note's folder (`null`).
const String kNoNoteFolderSentinel = '__no_note_folder__';

/// Sentinel returned by [showNoteColorPickerSheet] when resetting to default color (`null`).
const int kResetNoteColorSentinel = -1;

/// Result of creating or editing a [NoteFolder] or [NoteTag].
final class NamedColorResult {
  const NamedColorResult({required this.name, required this.colorHex});

  final String name;
  final int colorHex;
}

/// Dialog for creating or editing a [NoteFolder].
Future<NamedColorResult?> showNoteFolderEditorDialog(
  BuildContext context, {
  NoteFolder? existing,
}) {
  final l10n = context.l10n;
  return showDialog<NamedColorResult>(
    context: context,
    builder: (dialogContext) => _NamedColorEditorDialog(
      title: existing == null ? l10n.notesNewFolder : l10n.notesEditFolder,
      nameHint: l10n.notesFolderNameHint,
      inputKey: const ValueKey<String>('note_folder_name_input'),
      saveButtonKey: const ValueKey<String>('note_folder_save_button'),
      initialName: existing?.name ?? '',
      initialColorHex:
          existing?.colorHex ?? AppColors.categoryPalette[1].toARGB32(),
    ),
  );
}

/// Dialog for creating or editing a [NoteTag].
Future<NamedColorResult?> showNoteTagEditorDialog(
  BuildContext context, {
  NoteTag? existing,
}) {
  final l10n = context.l10n;
  return showDialog<NamedColorResult>(
    context: context,
    builder: (dialogContext) => _NamedColorEditorDialog(
      title: existing == null ? l10n.notesNewTag : l10n.notesEditTag,
      nameHint: l10n.notesTagNameHint,
      inputKey: const ValueKey<String>('note_tag_name_input'),
      saveButtonKey: const ValueKey<String>('note_tag_save_button'),
      initialName: existing?.name ?? '',
      initialColorHex:
          existing?.colorHex ?? AppColors.categoryPalette[2].toARGB32(),
    ),
  );
}

/// Bottom sheet letting the user pick a folder (or `No folder`) for a note.
Future<String?> showMoveNoteFolderSheet(
  BuildContext context, {
  required List<NoteFolder> folders,
  required String? selectedFolderId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => _MoveNoteFolderSheet(
      folders: folders,
      selectedFolderId: selectedFolderId,
    ),
  );
}

/// Bottom sheet letting the user assign/unassign tags on a note (and create new tags).
Future<Set<String>?> showSelectNoteTagsSheet(
  BuildContext context, {
  required Set<String> initialSelectedIds,
}) {
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) =>
        _SelectNoteTagsSheet(initialSelectedIds: initialSelectedIds),
  );
}

/// Bottom sheet for choosing an accent color for a note (`kResetNoteColorSentinel` = default).
Future<int?> showNoteColorPickerSheet(
  BuildContext context, {
  required int? selectedColorHex,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) =>
        _NoteColorPickerSheet(selectedColorHex: selectedColorHex),
  );
}

/// Bottom sheet for managing all note tags (create, rename/recolor, delete).
Future<void> showManageAllTagsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.okColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (sheetContext) => const _ManageAllTagsSheet(),
  );
}

class _NamedColorEditorDialog extends StatefulWidget {
  const _NamedColorEditorDialog({
    required this.title,
    required this.nameHint,
    required this.inputKey,
    required this.saveButtonKey,
    required this.initialName,
    required this.initialColorHex,
  });

  final String title;
  final String nameHint;
  final Key inputKey;
  final Key saveButtonKey;
  final String initialName;
  final int initialColorHex;

  @override
  State<_NamedColorEditorDialog> createState() =>
      _NamedColorEditorDialogState();
}

class _NamedColorEditorDialogState extends State<_NamedColorEditorDialog> {
  late final TextEditingController _nameController;
  late int _selectedColorHex;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedColorHex = widget.initialColorHex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context)
        .pop(NamedColorResult(name: name, colorHex: _selectedColorHex));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final canSave = _nameController.text.trim().isNotEmpty;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              key: widget.inputKey,
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: widget.nameHint,
                filled: true,
                fillColor: colors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.tasksListColorLabel,
              style: AppTypography.caption(colors),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppColors.categoryPalette.map((color) {
                final hex = color.toARGB32();
                final isSelected = hex == _selectedColorHex;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedColorHex = hex),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: colors.textPrimary, width: 2.5)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: widget.saveButtonKey,
          onPressed: canSave ? _submit : null,
          child: Text(
            l10n.actionSave,
            style: TextStyle(
              color: canSave ? colors.brandPrimary : colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MoveNoteFolderSheet extends StatelessWidget {
  const _MoveNoteFolderSheet({
    required this.folders,
    required this.selectedFolderId,
  });

  final List<NoteFolder> folders;
  final String? selectedFolderId;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.xs,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.noteChangeFolder,
                  style: AppTypography.cardTitle(colors),
                ),
              ),
            ),
            ListTile(
              key: const ValueKey<String>('note_folder_option_none'),
              leading: Icon(
                Icons.folder_off_outlined,
                color: colors.textSecondary,
              ),
              title: Text(
                l10n.notesNoFolder,
                style: AppTypography.body(colors),
              ),
              trailing: selectedFolderId == null
                  ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                  : null,
              onTap: () => Navigator.of(context).pop(kNoNoteFolderSentinel),
            ),
            for (final folder in folders)
              ListTile(
                key: ValueKey<String>('note_folder_option_${folder.id}'),
                leading: Icon(
                  Icons.folder_outlined,
                  color: Color(folder.colorHex),
                ),
                title: Text(folder.name, style: AppTypography.body(colors)),
                trailing: selectedFolderId == folder.id
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () => Navigator.of(context).pop(folder.id),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _SelectNoteTagsSheet extends ConsumerStatefulWidget {
  const _SelectNoteTagsSheet({required this.initialSelectedIds});

  final Set<String> initialSelectedIds;

  @override
  ConsumerState<_SelectNoteTagsSheet> createState() =>
      _SelectNoteTagsSheetState();
}

class _SelectNoteTagsSheetState extends ConsumerState<_SelectNoteTagsSheet> {
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<String>.of(widget.initialSelectedIds);
  }

  Future<void> _createTag() async {
    final result = await showNoteTagEditorDialog(context);
    if (result == null || !mounted) {
      return;
    }
    final created = await ref
        .read(notesControllerProvider.notifier)
        .saveTag(name: result.name, colorHex: result.colorHex);
    if (mounted) {
      setState(() => _selectedIds.add(created.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final tags = ref.watch(noteTagsProvider).asData?.value ?? const <NoteTag>[];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OkSheetHandle(),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.notesManageTags,
                      style: AppTypography.cardTitle(colors),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey<String>('note_tags_apply_button'),
                    onPressed: () => Navigator.of(context).pop(_selectedIds),
                    child: Text(
                      l10n.actionOk,
                      style: TextStyle(
                        color: colors.brandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final tag in tags)
                    FilterChip(
                      key: ValueKey<String>('note_tag_select_${tag.id}'),
                      label: Text(tag.name),
                      avatar: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Color(tag.colorHex),
                          shape: BoxShape.circle,
                        ),
                      ),
                      selected: _selectedIds.contains(tag.id),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedIds.add(tag.id);
                          } else {
                            _selectedIds.remove(tag.id);
                          }
                        });
                      },
                    ),
                  ActionChip(
                    key: const ValueKey<String>('note_tags_sheet_new_tag'),
                    avatar: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: colors.brandPrimary,
                    ),
                    label: Text(
                      l10n.notesNewTag,
                      style: TextStyle(color: colors.brandPrimary),
                    ),
                    onPressed: _createTag,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteColorPickerSheet extends StatelessWidget {
  const _NoteColorPickerSheet({required this.selectedColorHex});

  final int? selectedColorHex;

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
            Text(l10n.noteColorAction, style: AppTypography.cardTitle(colors)),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                InkWell(
                  key: const ValueKey<String>('note_color_default'),
                  borderRadius: BorderRadius.circular(24),
                  onTap: () =>
                      Navigator.of(context).pop(kResetNoteColorSentinel),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: selectedColorHex == null
                          ? Border.all(color: colors.brandPrimary, width: 2.5)
                          : null,
                    ),
                    child: Icon(
                      Icons.format_color_reset_outlined,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                for (final color in AppColors.categoryPalette)
                  InkWell(
                    key: ValueKey<String>('note_color_${color.toARGB32()}'),
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.of(context).pop(color.toARGB32()),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selectedColorHex == color.toARGB32()
                            ? Border.all(color: colors.textPrimary, width: 2.5)
                            : null,
                      ),
                      child: selectedColorHex == color.toARGB32()
                          ? const Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageAllTagsSheet extends ConsumerWidget {
  const _ManageAllTagsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final tags = ref.watch(noteTagsProvider).asData?.value ?? const <NoteTag>[];
    final notifier = ref.read(notesControllerProvider.notifier);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.notesManageTags,
                      style: AppTypography.cardTitle(colors),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey<String>('manage_tags_add_button'),
                    onPressed: () async {
                      final res = await showNoteTagEditorDialog(context);
                      if (res != null) {
                        await notifier.saveTag(
                          name: res.name,
                          colorHex: res.colorHex,
                        );
                      }
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.notesNewTag),
                  ),
                ],
              ),
            ),
            for (final tag in tags)
              ListTile(
                leading: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Color(tag.colorHex),
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(tag.name, style: AppTypography.body(colors)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IconButton(
                      tooltip: l10n.actionEdit,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () async {
                        final res = await showNoteTagEditorDialog(
                          context,
                          existing: tag,
                        );
                        if (res != null) {
                          await notifier.saveTag(
                            id: tag.id,
                            name: res.name,
                            colorHex: res.colorHex,
                          );
                        }
                      },
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.actionDelete,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: () => notifier.deleteTag(tag.id),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: colors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
