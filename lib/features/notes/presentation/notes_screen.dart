// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';
import 'package:ok_agenda/core/theme/app_spacing.dart';
import 'package:ok_agenda/core/theme/app_typography.dart';
import 'package:ok_agenda/core/widgets/ok_sheet_handle.dart';
import 'package:ok_agenda/features/notes/domain/note_enums.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/presentation/notes_controller.dart';
import 'package:ok_agenda/features/notes/presentation/notes_state.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_card.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/note_pickers.dart';
import 'package:ok_agenda/features/notes/presentation/widgets/notes_folder_drawer.dart';
import 'package:ok_agenda/l10n/app_localizations.dart';
import 'package:ok_agenda/l10n/l10n_extension.dart';

/// Main Notes screen (`/notes`) featuring Honor AppBar (`>≡`, Liste/Grille toggle,
/// Search, Sort/Options), [NotesFolderDrawer], horizontal tag/reminder quick filter bar,
/// *Épinglées* + *Autres notes* sections, and [NoteCard] grid/list views
/// (`08-SPEC-NOTES.md` section 1).
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _resolveTitle(
    NotesUiState uiState,
    List<NoteFolder> folders,
    AppLocalizations l10n,
  ) {
    if (uiState.selectedFolderId != null) {
      for (final folder in folders) {
        if (folder.id == uiState.selectedFolderId) {
          return folder.name;
        }
      }
    }
    return switch (uiState.smartView) {
      NoteSmartView.all => l10n.notesSmartAll,
      NoteSmartView.pinned => l10n.notesSmartPinned,
      NoteSmartView.withReminder => l10n.notesSmartWithReminder,
      NoteSmartView.linkedToCalendar => l10n.notesSmartLinkedCalendar,
    };
  }

  Future<void> _handleDelete(NoteItem note) async {
    final notifier = ref.read(notesControllerProvider.notifier);
    final deleted = await notifier.deleteNote(note.id);
    if (!mounted || deleted == null) {
      return;
    }
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.noteDeletedSnackbar),
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () {
              notifier.restoreNote(deleted);
            },
          ),
        ),
      );
  }

  Future<void> _handleMoveToFolder(NoteItem note) async {
    final folders =
        ref.read(noteFoldersProvider).asData?.value ?? const <NoteFolder>[];
    final picked = await showMoveNoteFolderSheet(
      context,
      folders: folders,
      selectedFolderId: note.folderId,
    );
    if (picked == null || !mounted) {
      return;
    }
    final nextFolderId = picked == kNoNoteFolderSentinel ? null : picked;
    await ref
        .read(notesControllerProvider.notifier)
        .moveNoteToFolder(note.id, nextFolderId);
  }

  Future<void> _handleDuplicate(NoteItem note) async {
    await ref.read(notesControllerProvider.notifier).duplicateNote(note.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noteDuplicatedMessage)),
      );
    }
  }

  Future<void> _showNoteActions(NoteItem note) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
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
            const OkSheetHandle(),
            ListTile(
              key: ValueKey<String>('note_action_pin_${note.id}'),
              leading: Icon(
                note.isPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                color: colors.textPrimary,
              ),
              title: Text(
                note.isPinned ? l10n.noteUnpinAction : l10n.notePinAction,
              ),
              onTap: () => Navigator.of(sheetContext).pop('pin'),
            ),
            ListTile(
              key: ValueKey<String>('note_action_folder_${note.id}'),
              leading: Icon(Icons.folder_outlined, color: colors.textPrimary),
              title: Text(l10n.noteChangeFolder),
              onTap: () => Navigator.of(sheetContext).pop('folder'),
            ),
            ListTile(
              key: ValueKey<String>('note_action_duplicate_${note.id}'),
              leading: Icon(Icons.copy_outlined, color: colors.textPrimary),
              title: Text(l10n.actionDuplicate),
              onTap: () => Navigator.of(sheetContext).pop('duplicate'),
            ),
            ListTile(
              key: ValueKey<String>('note_action_delete_${note.id}'),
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
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case 'pin':
        await ref.read(notesControllerProvider.notifier).togglePin(note.id);
      case 'folder':
        await _handleMoveToFolder(note);
      case 'duplicate':
        await _handleDuplicate(note);
      case 'delete':
        await _handleDelete(note);
    }
  }

  void _openSortAndOptionsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.okColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) => _NotesSortAndOptionsSheet(
        onManageTags: () {
          Navigator.of(sheetContext).pop();
          showManageAllTagsSheet(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(notesControllerProvider);
    final notifier = ref.read(notesControllerProvider.notifier);
    final folders =
        ref.watch(noteFoldersProvider).asData?.value ?? const <NoteFolder>[];
    final tags = ref.watch(noteTagsProvider).asData?.value ?? const <NoteTag>[];
    final filtered = ref.watch(filteredNotesProvider);
    final now = ref.watch(clockProvider).now();
    final title = _resolveTitle(uiState, folders, l10n);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.background,
      drawer: const NotesFolderDrawer(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _NotesAppBar(
              title: title,
              layoutMode: uiState.layoutMode,
              onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              onToggleLayout: notifier.toggleLayoutMode,
              onOpenSearch: () => context.push('/search?tab=notes'),
              onOpenOptions: _openSortAndOptionsSheet,
            ),
            _NotesQuickFilterBar(
              tags: tags,
              selectedTagIds: uiState.selectedTagIds,
              onlyWithReminder: uiState.onlyWithReminder,
              onToggleReminder: notifier.toggleOnlyWithReminder,
              onToggleTag: notifier.toggleTagFilter,
              onClearFilters: notifier.clearQuickFilters,
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const _NotesEmptyState()
                  : ListView(
                      key: ValueKey<String>(
                        uiState.layoutMode == NotesLayoutMode.grid
                            ? 'notes_grid_view'
                            : 'notes_list_view',
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenHorizontal,
                        96,
                      ),
                      children: <Widget>[
                        if (filtered.pinned.isNotEmpty) ...<Widget>[
                          _NotesSectionHeader(title: l10n.notesSmartPinned),
                          _NotesCollectionView(
                            notes: filtered.pinned,
                            layoutMode: uiState.layoutMode,
                            now: now,
                            onTap: (note) => context.push(
                              '/notes/${Uri.encodeComponent(note.id)}',
                            ),
                            onLongPress: _showNoteActions,
                            onTogglePin: (note) => notifier.togglePin(note.id),
                            onMoveFolder: _handleMoveToFolder,
                            onDelete: _handleDelete,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (filtered.others.isNotEmpty) ...<Widget>[
                          if (filtered.pinned.isNotEmpty)
                            _NotesSectionHeader(title: l10n.notesSectionOthers),
                          _NotesCollectionView(
                            notes: filtered.others,
                            layoutMode: uiState.layoutMode,
                            now: now,
                            onTap: (note) => context.push(
                              '/notes/${Uri.encodeComponent(note.id)}',
                            ),
                            onLongPress: _showNoteActions,
                            onTogglePin: (note) => notifier.togglePin(note.id),
                            onMoveFolder: _handleMoveToFolder,
                            onDelete: _handleDelete,
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesAppBar extends StatelessWidget {
  const _NotesAppBar({
    required this.title,
    required this.layoutMode,
    required this.onOpenDrawer,
    required this.onToggleLayout,
    required this.onOpenSearch,
    required this.onOpenOptions,
  });

  final String title;
  final NotesLayoutMode layoutMode;
  final VoidCallback onOpenDrawer;
  final VoidCallback onToggleLayout;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenOptions;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final isGrid = layoutMode == NotesLayoutMode.grid;

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      child: Row(
        children: <Widget>[
          IconButton(
            key: const ValueKey<String>('notes_drawer_button'),
            tooltip: l10n.notesDrawerOpenSemantic,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onOpenDrawer,
            icon: Icon(Icons.menu_open_rounded, color: colors.textPrimary),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.pageTitle(colors),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('notes_layout_toggle'),
            tooltip: isGrid ? l10n.notesLayoutToList : l10n.notesLayoutToGrid,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onToggleLayout,
            icon: Icon(
              isGrid ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
              color: colors.textPrimary,
            ),
          ),
          IconButton(
            key: const ValueKey<String>('notes_search_button'),
            tooltip: l10n.actionSearch,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onOpenSearch,
            icon: Icon(Icons.search_rounded, color: colors.textPrimary),
          ),
          IconButton(
            key: const ValueKey<String>('notes_sort_button'),
            tooltip: l10n.actionMore,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onOpenOptions,
            icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _NotesQuickFilterBar extends StatelessWidget {
  const _NotesQuickFilterBar({
    required this.tags,
    required this.selectedTagIds,
    required this.onlyWithReminder,
    required this.onToggleReminder,
    required this.onToggleTag,
    required this.onClearFilters,
  });

  final List<NoteTag> tags;
  final Set<String> selectedTagIds;
  final bool onlyWithReminder;
  final VoidCallback onToggleReminder;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final hasAnyFilter = onlyWithReminder || selectedTagIds.isNotEmpty;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: 4,
      ),
      child: Row(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              key: const ValueKey<String>('notes_quick_filter_reminder'),
              avatar: Icon(
                Icons.notifications_active_outlined,
                size: 16,
                color: onlyWithReminder
                    ? colors.brandPrimary
                    : colors.textSecondary,
              ),
              label: Text(l10n.notesSmartWithReminder),
              selected: onlyWithReminder,
              onSelected: (_) => onToggleReminder(),
            ),
          ),
          for (final tag in tags)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                key: ValueKey<String>('notes_quick_filter_tag_${tag.id}'),
                avatar: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: Color(tag.colorHex),
                    shape: BoxShape.circle,
                  ),
                ),
                label: Text(tag.name),
                selected: selectedTagIds.contains(tag.id),
                onSelected: (_) => onToggleTag(tag.id),
              ),
            ),
          if (hasAnyFilter)
            ActionChip(
              key: const ValueKey<String>('notes_quick_filter_clear'),
              avatar: Icon(
                Icons.close_rounded,
                size: 16,
                color: colors.textSecondary,
              ),
              label: Text(l10n.noteClearFilters),
              onPressed: onClearFilters,
            ),
        ],
      ),
    );
  }
}

class _NotesSectionHeader extends StatelessWidget {
  const _NotesSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: AppTypography.sectionHeader(colors)
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _NotesCollectionView extends StatelessWidget {
  const _NotesCollectionView({
    required this.notes,
    required this.layoutMode,
    required this.now,
    required this.onTap,
    required this.onLongPress,
    required this.onTogglePin,
    required this.onMoveFolder,
    required this.onDelete,
  });

  final List<NoteItem> notes;
  final NotesLayoutMode layoutMode;
  final DateTime now;
  final ValueChanged<NoteItem> onTap;
  final ValueChanged<NoteItem> onLongPress;
  final ValueChanged<NoteItem> onTogglePin;
  final ValueChanged<NoteItem> onMoveFolder;
  final ValueChanged<NoteItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (layoutMode == NotesLayoutMode.list) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: Slidable(
                  key: ValueKey<String>('note_slidable_${note.id}'),
                  endActionPane: ActionPane(
                    motion: const DrawerMotion(),
                    extentRatio: 0.66,
                    children: <Widget>[
                      SlidableAction(
                        key: ValueKey<String>('note_swipe_pin_${note.id}'),
                        onPressed: (_) => onTogglePin(note),
                        backgroundColor: const Color(0xFFB45309),
                        foregroundColor: Colors.white,
                        icon: note.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        label: note.isPinned
                            ? l10n.noteUnpinAction
                            : l10n.notePinAction,
                      ),
                      SlidableAction(
                        key: ValueKey<String>('note_swipe_folder_${note.id}'),
                        onPressed: (_) => onMoveFolder(note),
                        backgroundColor: const Color(0xFF5B21B6),
                        foregroundColor: Colors.white,
                        icon: Icons.folder_outlined,
                        label: l10n.notesFoldersSection,
                      ),
                      SlidableAction(
                        key: ValueKey<String>('note_swipe_delete_${note.id}'),
                        onPressed: (_) => onDelete(note),
                        backgroundColor: const Color(0xFFB91C1C),
                        foregroundColor: Colors.white,
                        icon: Icons.delete_outline_rounded,
                        label: l10n.actionDelete,
                      ),
                    ],
                  ),
                  child: NoteCard(
                    note: note,
                    now: now,
                    onTap: () => onTap(note),
                    onLongPress: () => onLongPress(note),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    // Balanced 2-column masonry-style grid without clipping card heights.
    final leftColumn = <NoteItem>[];
    final rightColumn = <NoteItem>[];
    for (var i = 0; i < notes.length; i++) {
      if (i.isEven) {
        leftColumn.add(notes[i]);
      } else {
        rightColumn.add(notes[i]);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final note in leftColumn)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: NoteCard(
                    note: note,
                    now: now,
                    onTap: () => onTap(note),
                    onLongPress: () => onLongPress(note),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final note in rightColumn)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: NoteCard(
                    note: note,
                    now: now,
                    onTap: () => onTap(note),
                    onLongPress: () => onLongPress(note),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotesEmptyState extends StatelessWidget {
  const _NotesEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.okColors;
    final l10n = context.l10n;

    return Center(
      key: const ValueKey<String>('notes_empty_state'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.sticky_note_2_outlined,
              size: 56,
              color: colors.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.notesEmptyTitle,
              style: AppTypography.cardTitle(colors),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.notesEmptySubtitle,
              style: AppTypography.body(colors)
                  .copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesSortAndOptionsSheet extends ConsumerWidget {
  const _NotesSortAndOptionsSheet({required this.onManageTags});

  final VoidCallback onManageTags;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.okColors;
    final l10n = context.l10n;
    final uiState = ref.watch(notesControllerProvider);
    final notifier = ref.read(notesControllerProvider.notifier);

    final options = <({NoteSortBy value, String label, String key})>[
      (
        value: NoteSortBy.updatedAt,
        label: l10n.notesSortByUpdated,
        key: 'notes_sort_updated',
      ),
      (
        value: NoteSortBy.createdAt,
        label: l10n.notesSortByCreated,
        key: 'notes_sort_created',
      ),
      (
        value: NoteSortBy.reminderAt,
        label: l10n.notesSortByReminder,
        key: 'notes_sort_reminder',
      ),
      (
        value: NoteSortBy.title,
        label: l10n.notesSortByTitle,
        key: 'notes_sort_title',
      ),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const OkSheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Text(
                l10n.tasksSortByTitle.toUpperCase(),
                style: AppTypography.sectionHeader(colors),
              ),
            ),
            for (final option in options)
              ListTile(
                key: ValueKey<String>(option.key),
                title: Text(option.label, style: AppTypography.body(colors)),
                trailing: uiState.sortBy == option.value
                    ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                    : null,
                onTap: () {
                  notifier.setSortBy(option.value);
                  Navigator.of(context).pop();
                },
              ),
            Divider(height: 1, color: colors.divider),
            ListTile(
              key: const ValueKey<String>('notes_options_manage_tags'),
              leading: Icon(
                Icons.label_outline_rounded,
                color: colors.textPrimary,
              ),
              title: Text(
                l10n.notesManageTags,
                style: AppTypography.body(colors),
              ),
              onTap: onManageTags,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
