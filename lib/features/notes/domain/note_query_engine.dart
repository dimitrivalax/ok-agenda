// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/notes/domain/note_enums.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';

/// Filter & sort configuration for [NoteQueryEngine].
final class NoteFilterConfig {
  const NoteFilterConfig({
    this.smartView = NoteSmartView.all,
    this.selectedFolderId,
    this.selectedTagIds = const <String>{},
    this.onlyWithReminder = false,
    this.sortBy = NoteSortBy.updatedAt,
  });

  final NoteSmartView smartView;

  /// When non-null, scopes notes to this folder instead of [smartView].
  final String? selectedFolderId;

  /// Multi-select tag IDs (notes must match all selected tags).
  final Set<String> selectedTagIds;

  /// Quick filter pill toggle for notes with an active reminder.
  final bool onlyWithReminder;

  final NoteSortBy sortBy;

  NoteFilterConfig copyWith({
    NoteSmartView? smartView,
    String? selectedFolderId,
    bool clearSelectedFolder = false,
    Set<String>? selectedTagIds,
    bool? onlyWithReminder,
    NoteSortBy? sortBy,
  }) {
    return NoteFilterConfig(
      smartView: smartView ?? this.smartView,
      selectedFolderId: clearSelectedFolder
          ? null
          : (selectedFolderId ?? this.selectedFolderId),
      selectedTagIds: selectedTagIds ?? this.selectedTagIds,
      onlyWithReminder: onlyWithReminder ?? this.onlyWithReminder,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

/// Partitioned result displayed by `NotesScreen` (`Épinglées` + `Autres notes`).
final class FilteredNotesResult {
  const FilteredNotesResult({required this.pinned, required this.others});

  final List<NoteItem> pinned;
  final List<NoteItem> others;

  bool get isEmpty => pinned.isEmpty && others.isEmpty;
  int get totalCount => pinned.length + others.length;
}

/// Live counts displayed in `NotesFolderDrawer`.
final class NoteViewCounts {
  const NoteViewCounts({
    required this.all,
    required this.pinned,
    required this.withReminder,
    required this.linkedToCalendar,
    required this.byFolderId,
    required this.byTagId,
  });

  final int all;
  final int pinned;
  final int withReminder;
  final int linkedToCalendar;
  final Map<String, int> byFolderId;
  final Map<String, int> byTagId;
}

/// Pure Dart filtering, sorting, section-partitioning, and count engine for Notes.
abstract final class NoteQueryEngine {
  /// Computes drawer badge counts across all non-archived notes.
  static NoteViewCounts computeCounts(List<NoteItem> allNotes) {
    var all = 0;
    var pinned = 0;
    var withReminder = 0;
    var linkedToCalendar = 0;
    final byFolderId = <String, int>{};
    final byTagId = <String, int>{};

    for (final note in allNotes) {
      if (note.isArchived) {
        continue;
      }
      all++;
      if (note.isPinned) {
        pinned++;
      }
      if (note.hasReminder) {
        withReminder++;
      }
      if (note.isLinkedToCalendar) {
        linkedToCalendar++;
      }
      if (note.folderId != null && note.folderId!.isNotEmpty) {
        byFolderId[note.folderId!] = (byFolderId[note.folderId!] ?? 0) + 1;
      }
      for (final tag in note.tags) {
        byTagId[tag.id] = (byTagId[tag.id] ?? 0) + 1;
      }
    }

    return NoteViewCounts(
      all: all,
      pinned: pinned,
      withReminder: withReminder,
      linkedToCalendar: linkedToCalendar,
      byFolderId: byFolderId,
      byTagId: byTagId,
    );
  }

  /// Filters, sorts, and partitions [allNotes] into `pinned` and `others`.
  static FilteredNotesResult filterAndSort({
    required List<NoteItem> allNotes,
    required NoteFilterConfig config,
  }) {
    final matching = allNotes.where((note) {
      if (note.isArchived) {
        return false;
      }

      if (config.selectedFolderId != null) {
        if (note.folderId != config.selectedFolderId) {
          return false;
        }
      } else {
        switch (config.smartView) {
          case NoteSmartView.all:
            break;
          case NoteSmartView.pinned:
            if (!note.isPinned) {
              return false;
            }
          case NoteSmartView.withReminder:
            if (!note.hasReminder) {
              return false;
            }
          case NoteSmartView.linkedToCalendar:
            if (!note.isLinkedToCalendar) {
              return false;
            }
        }
      }

      if (config.onlyWithReminder && !note.hasReminder) {
        return false;
      }

      if (config.selectedTagIds.isNotEmpty) {
        final noteTagIds = note.tags.map((t) => t.id).toSet();
        for (final requiredTagId in config.selectedTagIds) {
          if (!noteTagIds.contains(requiredTagId)) {
            return false;
          }
        }
      }

      return true;
    }).toList();

    final sorted = sortNotes(matching, config.sortBy);
    final pinned = <NoteItem>[];
    final others = <NoteItem>[];
    for (final note in sorted) {
      if (note.isPinned) {
        pinned.add(note);
      } else {
        others.add(note);
      }
    }
    return FilteredNotesResult(pinned: pinned, others: others);
  }

  /// Sorts [input] according to [sortBy] without mutating the input list.
  static List<NoteItem> sortNotes(List<NoteItem> input, NoteSortBy sortBy) {
    final sorted = List<NoteItem>.of(input);
    sorted.sort((a, b) {
      int cmp;
      switch (sortBy) {
        case NoteSortBy.updatedAt:
          cmp = b.updatedAt.compareTo(a.updatedAt);
        case NoteSortBy.createdAt:
          cmp = b.createdAt.compareTo(a.createdAt);
        case NoteSortBy.reminderAt:
          cmp = _compareNullableDateAsc(a.reminderAt, b.reminderAt);
        case NoteSortBy.title:
          cmp = a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
      if (cmp != 0) {
        return cmp;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return sorted;
  }

  static int _compareNullableDateAsc(DateTime? a, DateTime? b) {
    if (a == null && b == null) {
      return 0;
    }
    if (a == null) {
      return 1;
    }
    if (b == null) {
      return -1;
    }
    return a.compareTo(b);
  }
}
