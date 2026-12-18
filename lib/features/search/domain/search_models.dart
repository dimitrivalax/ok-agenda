// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

/// The 3 module tabs in the unified search screen (`09-SPEC-TRANSVERSAL.md`).
enum SearchTab {
  events,
  tasks,
  notes;

  /// Parses the optional `/search?tab=` GoRouter query parameter.
  static SearchTab fromQueryParam(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'tasks' || 'todo' => SearchTab.tasks,
      'notes' => SearchTab.notes,
      _ => SearchTab.events,
    };
  }
}

/// Matched event, public holiday, or contact birthday in unified search.
final class EventSearchHit {
  const EventSearchHit({
    required this.item,
    required this.relevanceScore,
    this.matchedContext,
  });

  final CalendarItem item;
  final int relevanceScore;

  /// Optional secondary snippet (e.g. matched location, description, or attendee).
  final String? matchedContext;

  DateTime get startAt => item.startAt;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is EventSearchHit &&
            other.item == item &&
            other.relevanceScore == relevanceScore &&
            other.matchedContext == matchedContext;
  }

  @override
  int get hashCode => Object.hash(item, relevanceScore, matchedContext);
}

/// Matched task in unified search with optional list & matched subtask context.
final class TaskSearchHit {
  const TaskSearchHit({
    required this.task,
    required this.relevanceScore,
    this.listName,
    this.listColorHex,
    this.matchedSubtaskTitle,
  });

  final TaskItem task;
  final int relevanceScore;
  final String? listName;
  final int? listColorHex;
  final String? matchedSubtaskTitle;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TaskSearchHit &&
            other.task == task &&
            other.relevanceScore == relevanceScore &&
            other.listName == listName &&
            other.listColorHex == listColorHex &&
            other.matchedSubtaskTitle == matchedSubtaskTitle;
  }

  @override
  int get hashCode => Object.hash(
    task,
    relevanceScore,
    listName,
    listColorHex,
    matchedSubtaskTitle,
  );
}

/// Matched note in unified search with optional folder name context.
final class NoteSearchHit {
  const NoteSearchHit({
    required this.note,
    required this.relevanceScore,
    this.folderName,
  });

  final NoteItem note;
  final int relevanceScore;
  final String? folderName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NoteSearchHit &&
            other.note == note &&
            other.relevanceScore == relevanceScore &&
            other.folderName == folderName;
  }

  @override
  int get hashCode => Object.hash(note, relevanceScore, folderName);
}

/// Aggregated search results across Events, Tasks, and Notes.
final class UnifiedSearchResult {
  const UnifiedSearchResult({
    required this.query,
    this.events = const <EventSearchHit>[],
    this.tasks = const <TaskSearchHit>[],
    this.notes = const <NoteSearchHit>[],
  });

  const UnifiedSearchResult.empty([this.query = ''])
    : events = const <EventSearchHit>[],
      tasks = const <TaskSearchHit>[],
      notes = const <NoteSearchHit>[];

  final String query;
  final List<EventSearchHit> events;
  final List<TaskSearchHit> tasks;
  final List<NoteSearchHit> notes;

  int countFor(SearchTab tab) {
    return switch (tab) {
      SearchTab.events => events.length,
      SearchTab.tasks => tasks.length,
      SearchTab.notes => notes.length,
    };
  }

  bool isTabEmpty(SearchTab tab) => countFor(tab) == 0;

  bool get isEmpty => events.isEmpty && tasks.isEmpty && notes.isEmpty;

  int get totalCount => events.length + tasks.length + notes.length;
}
