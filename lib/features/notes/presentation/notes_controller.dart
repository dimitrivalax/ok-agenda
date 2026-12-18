// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/notes/domain/note_enums.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/domain/note_query_engine.dart';
import 'package:ok_agenda/features/notes/presentation/notes_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'notes_controller.g.dart';

/// Session-persistent controller for `NotesScreen` (`/notes`):
/// active smart view / folder, multi-tag filters, reminder filter pill,
/// sort order, list/grid layout toggle, and note/folder/tag mutations.
@Riverpod(keepAlive: true)
class NotesController extends _$NotesController {
  static const Uuid _uuid = Uuid();

  @override
  NotesUiState build() => const NotesUiState();

  void selectSmartView(NoteSmartView view) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(
        smartView: view,
        clearSelectedFolder: true,
        onlyWithReminder: false,
      ),
    );
  }

  void selectFolder(String folderId) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(selectedFolderId: folderId),
    );
  }

  void toggleTagFilter(String tagId) {
    final next = Set<String>.of(state.selectedTagIds);
    if (!next.remove(tagId)) {
      next.add(tagId);
    }
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(selectedTagIds: next),
    );
  }

  void toggleOnlyWithReminder() {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(
        onlyWithReminder: !state.onlyWithReminder,
      ),
    );
  }

  void clearQuickFilters() {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(
        selectedTagIds: const <String>{},
        onlyWithReminder: false,
      ),
    );
  }

  void setSortBy(NoteSortBy sortBy) {
    state = state.copyWith(
      filterConfig: state.filterConfig.copyWith(sortBy: sortBy),
    );
  }

  void toggleLayoutMode() {
    state = state.copyWith(
      layoutMode: state.layoutMode == NotesLayoutMode.grid
          ? NotesLayoutMode.list
          : NotesLayoutMode.grid,
    );
  }

  Future<void> togglePin(String noteId) {
    return ref.read(noteRepositoryProvider).togglePin(noteId);
  }

  Future<void> moveNoteToFolder(String noteId, String? folderId) {
    return ref.read(noteRepositoryProvider).moveNoteToFolder(noteId, folderId);
  }

  Future<NoteItem?> duplicateNote(String noteId) {
    return ref.read(noteRepositoryProvider).duplicateNote(noteId);
  }

  Future<NoteItem?> deleteNote(String noteId) {
    return ref.read(noteRepositoryProvider).deleteNote(noteId);
  }

  Future<void> restoreNote(NoteItem snapshot) {
    return ref.read(noteRepositoryProvider).restoreNote(snapshot);
  }

  Future<NoteFolder> saveFolder({
    String? id,
    required String name,
    required int colorHex,
    int sortOrder = 0,
  }) {
    return ref
        .read(noteRepositoryProvider)
        .saveFolder(
          NoteFolder(
            id: id ?? _uuid.v4(),
            name: name.trim(),
            colorHex: colorHex,
            sortOrder: sortOrder,
          ),
        );
  }

  Future<void> deleteFolder(String folderId) async {
    await ref.read(noteRepositoryProvider).deleteFolder(folderId);
    if (state.selectedFolderId == folderId) {
      selectSmartView(NoteSmartView.all);
    }
  }

  Future<NoteTag> saveTag({
    String? id,
    required String name,
    required int colorHex,
  }) {
    return ref
        .read(noteRepositoryProvider)
        .saveTag(NoteTag(id: id ?? '', name: name.trim(), colorHex: colorHex));
  }

  Future<void> deleteTag(String tagId) async {
    await ref.read(noteRepositoryProvider).deleteTag(tagId);
    if (state.selectedTagIds.contains(tagId)) {
      final next = Set<String>.of(state.selectedTagIds)..remove(tagId);
      state = state.copyWith(
        filterConfig: state.filterConfig.copyWith(selectedTagIds: next),
      );
    }
  }
}

/// Reactive stream of all [NoteFolder]s.
@riverpod
Stream<List<NoteFolder>> noteFolders(Ref ref) {
  return ref.watch(noteRepositoryProvider).watchFolders();
}

/// Reactive stream of all [NoteTag]s.
@riverpod
Stream<List<NoteTag>> noteTags(Ref ref) {
  return ref.watch(noteRepositoryProvider).watchTags();
}

/// Reactive stream of all non-archived [NoteItem]s (with tags & attachments hydrated).
@riverpod
Stream<List<NoteItem>> allNotes(Ref ref) {
  return ref.watch(noteRepositoryProvider).watchAllNotes();
}

/// Reactive stream of a single [NoteItem] for `NoteEditorScreen`.
@riverpod
Stream<NoteItem?> noteDetail(Ref ref, String noteId) {
  return ref.watch(noteRepositoryProvider).watchNoteById(noteId);
}

/// Derived filtered & sorted notes partitioned into `pinned` and `others`.
@riverpod
FilteredNotesResult filteredNotes(Ref ref) {
  final notes = ref.watch(allNotesProvider).asData?.value ?? const <NoteItem>[];
  final uiState = ref.watch(notesControllerProvider);
  return NoteQueryEngine.filterAndSort(
    allNotes: notes,
    config: uiState.filterConfig,
  );
}

/// Derived live badge counts for `NotesFolderDrawer`.
@riverpod
NoteViewCounts noteViewCounts(Ref ref) {
  final notes = ref.watch(allNotesProvider).asData?.value ?? const <NoteItem>[];
  return NoteQueryEngine.computeCounts(notes);
}
