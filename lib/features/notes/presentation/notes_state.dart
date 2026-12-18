// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter/foundation.dart';
import 'package:ok_agenda/features/notes/domain/note_enums.dart';
import 'package:ok_agenda/features/notes/domain/note_query_engine.dart';

/// Session-persistent UI state for `NotesScreen` (`/notes`).
@immutable
final class NotesUiState {
  const NotesUiState({
    this.filterConfig = const NoteFilterConfig(),
    this.layoutMode = NotesLayoutMode.grid,
  });

  final NoteFilterConfig filterConfig;
  final NotesLayoutMode layoutMode;

  NoteSmartView get smartView => filterConfig.smartView;
  String? get selectedFolderId => filterConfig.selectedFolderId;
  Set<String> get selectedTagIds => filterConfig.selectedTagIds;
  bool get onlyWithReminder => filterConfig.onlyWithReminder;
  NoteSortBy get sortBy => filterConfig.sortBy;

  NotesUiState copyWith({
    NoteFilterConfig? filterConfig,
    NotesLayoutMode? layoutMode,
  }) {
    return NotesUiState(
      filterConfig: filterConfig ?? this.filterConfig,
      layoutMode: layoutMode ?? this.layoutMode,
    );
  }
}
