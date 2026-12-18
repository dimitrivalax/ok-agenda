// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/features/notes/domain/note_enums.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/presentation/notes_controller.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_pickers.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Slide-out drawer showing smart note views, custom folders (`note_folders`),
/// and multi-selectable colored tags (`note_tags`, `08-SPEC-NOTES.md` section 1.2).
class NotesFolderDrawer extends ConsumerWidget {
  const NotesFolderDrawer({super.key});

  Future<void> _openCreateOrEditFolder(
    BuildContext context,
    WidgetRef ref, {
    NoteFolder? existing,
  }) async {
    final result = await showNoteFolderEditorDialog(
      context,
      existing: existing,
    );
    if (result == null || !context.mounted) {
      return;
    }
    final folders =
        ref.read(noteFoldersProvider).asData?.value ?? const <NoteFolder>[];
    await ref
        .read(notesControllerProvider.notifier)
        .saveFolder(
          id: existing?.id,
          name: result.name,
          colorHex: result.colorHex,
          sortOrder: existing?.sortOrder ?? folders.length,
        );
  }

  Future<void> _showFolderActions(
    BuildContext context,
    WidgetRef ref,
    NoteFolder folder,
  ) async {
    final colors = context.okColors;
    final l10n = context.l10n;
    final action = await showModalBottomSheet<String>(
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
            ListTile(
              key: ValueKey<String>('note_folder_menu_edit_${folder.id}'),
              leading: Icon(Icons.edit_outlined, color: colors.textPrimary),
              title: Text(l10n.notesEditFolder),
              onTap: () => Navigator.of(sheetContext).pop('edit'),
            ),
            ListTile(
              key: ValueKey<String>('note_folder_menu_delete_${folder.id}'),
              leading: Icon(Icons.delete_outline_rounded, color: colors.danger),
              title: Text(
                l10n.actionDelete,
                style: TextStyle(color: colors.danger),
              ),
              onTap: () => Navigator.of(sheetContext).pop('delete'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }
    if (action == 'edit') {
      await _openCreateOrEditFolder(context, ref, existing: folder);
    } else if (action == 'delete') {
      await ref.read(notesControllerProvider.notifier).deleteFolder(folder.id);
    }
  }

  Future<void> _openCreateOrEditTag(
    BuildContext context,
    WidgetRef ref, {
    NoteTag? existing,
  }) async {
    final result = await showNoteTagEditorDialog(context, existing: existing);
    if (result == null || !context.mounted) {
      return;
    }
    await ref
        .read(notesControllerProvider.notifier)
        .saveTag(
          id: existing?.id,
          name: result.name,
          colorHex: result.colorHex,
        );
  }

  Future<void> _showTagActions(
    BuildContext context,
    WidgetRef ref,
    NoteTag tag,
  ) async {
    final colors = context.okColors;
    final l10n = context.l10n;
    final action = await showModalBottomSheet<String>(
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
            ListTile(
              leading: Icon(Icons.edit_outlined, color: colors.textPrimary),
              title: Text(l10n.notesEditTag),
              onTap: () => Navigator.of(sheetContext).pop('edit'),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: colors.danger),
              title: Text(
                l10n.actionDelete,
                style: TextStyle(color: colors.danger),
              ),
              onTap: () => Navigator.of(sheetContext).pop('delete'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }
    if (action == 'edit') {
      await _openCreateOrEditTag(context, ref, existing: tag);
    } else if (action == 'delete') {
      await ref.read(notesControllerProvider.notifier).deleteTag(tag.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(notesControllerProvider);
    final notifier = ref.read(notesControllerProvider.notifier);
    final folders =
        ref.watch(noteFoldersProvider).asData?.value ?? const <NoteFolder>[];
    final tags = ref.watch(noteTagsProvider).asData?.value ?? const <NoteTag>[];
    final counts = ref.watch(noteViewCountsProvider);

    return Drawer(
      key: const ValueKey<String>('notes_folder_drawer'),
      backgroundColor: colors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
              child: Text(
                l10n.notesDrawerTitle,
                style: AppTypography.pageTitle(colors),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: <Widget>[
                  _DrawerNavRow(
                    tileKey: const ValueKey<String>('notes_drawer_all'),
                    icon: Icons.sticky_note_2_outlined,
                    iconColor: colors.brandPrimary,
                    label: l10n.notesSmartAll,
                    count: counts.all,
                    selected:
                        uiState.selectedFolderId == null &&
                        uiState.smartView == NoteSmartView.all,
                    onTap: () {
                      notifier.selectSmartView(NoteSmartView.all);
                      Navigator.of(context).pop();
                    },
                  ),
                  _DrawerNavRow(
                    tileKey: const ValueKey<String>('notes_drawer_pinned'),
                    icon: Icons.push_pin_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    label: l10n.notesSmartPinned,
                    count: counts.pinned,
                    selected:
                        uiState.selectedFolderId == null &&
                        uiState.smartView == NoteSmartView.pinned,
                    onTap: () {
                      notifier.selectSmartView(NoteSmartView.pinned);
                      Navigator.of(context).pop();
                    },
                  ),
                  _DrawerNavRow(
                    tileKey: const ValueKey<String>('notes_drawer_reminder'),
                    icon: Icons.notifications_active_outlined,
                    iconColor: const Color(0xFF2F7CF6),
                    label: l10n.notesSmartWithReminder,
                    count: counts.withReminder,
                    selected:
                        uiState.selectedFolderId == null &&
                        uiState.smartView == NoteSmartView.withReminder,
                    onTap: () {
                      notifier.selectSmartView(NoteSmartView.withReminder);
                      Navigator.of(context).pop();
                    },
                  ),
                  _DrawerNavRow(
                    tileKey: const ValueKey<String>('notes_drawer_linked'),
                    icon: Icons.calendar_today_outlined,
                    iconColor: const Color(0xFF7E7DF0),
                    label: l10n.notesSmartLinkedCalendar,
                    count: counts.linkedToCalendar,
                    selected:
                        uiState.selectedFolderId == null &&
                        uiState.smartView == NoteSmartView.linkedToCalendar,
                    onTap: () {
                      notifier.selectSmartView(NoteSmartView.linkedToCalendar);
                      Navigator.of(context).pop();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Divider(height: 1, color: colors.divider),
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            l10n.notesFoldersSection.toUpperCase(),
                            style: AppTypography.sectionHeader(colors),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey<String>(
                          'notes_drawer_new_folder_button',
                        ),
                        tooltip: l10n.notesNewFolder,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () => _openCreateOrEditFolder(context, ref),
                        icon: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: colors.brandPrimary,
                        ),
                      ),
                    ],
                  ),
                  for (final folder in folders)
                    _DrawerNavRow(
                      tileKey: ValueKey<String>(
                        'notes_drawer_folder_${folder.id}',
                      ),
                      icon: Icons.folder_outlined,
                      iconColor: Color(folder.colorHex),
                      label: folder.name,
                      count: counts.byFolderId[folder.id] ?? 0,
                      selected: uiState.selectedFolderId == folder.id,
                      onTap: () {
                        notifier.selectFolder(folder.id);
                        Navigator.of(context).pop();
                      },
                      onLongPress: () =>
                          _showFolderActions(context, ref, folder),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Divider(height: 1, color: colors.divider),
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            l10n.notesTagsSection.toUpperCase(),
                            style: AppTypography.sectionHeader(colors),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey<String>(
                          'notes_drawer_new_tag_button',
                        ),
                        tooltip: l10n.notesNewTag,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () => _openCreateOrEditTag(context, ref),
                        icon: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: colors.brandPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final tag in tags)
                            GestureDetector(
                              onLongPress: () =>
                                  _showTagActions(context, ref, tag),
                              child: FilterChip(
                                key: ValueKey<String>(
                                  'notes_drawer_tag_${tag.id}',
                                ),
                                avatar: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Color(tag.colorHex),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                label: Text(
                                  '${tag.name} (${counts.byTagId[tag.id] ?? 0})',
                                ),
                                selected: uiState.selectedTagIds.contains(
                                  tag.id,
                                ),
                                onSelected: (_) =>
                                    notifier.toggleTagFilter(tag.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavRow extends StatelessWidget {
  const _DrawerNavRow({
    required this.tileKey,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final Key tileKey;
  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Material(
      color: selected ? colors.brandPrimaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: tileKey,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(colors).copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? colors.brandPrimary : colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: AppTypography.caption(colors).copyWith(
                  color: selected ? colors.brandPrimary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
