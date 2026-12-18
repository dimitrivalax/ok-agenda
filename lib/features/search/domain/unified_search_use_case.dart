// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/domain/note_repository.dart';
import 'package:ok_agenda/features/search/domain/search_models.dart';
import 'package:ok_agenda/features/search/domain/text_normalizer.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:ok_agenda/features/tasks/domain/task_repository.dart';

/// Pure Dart unified search use case across Events (including holidays and
/// contact birthdays), Tasks (including subtasks & lists), and Notes (including
/// checklists, folders, and tags) (`09-SPEC-TRANSVERSAL.md` section 1.2).
final class UnifiedSearchUseCase {
  const UnifiedSearchUseCase({
    required this._calendarRepository,
    required this._taskRepository,
    required this._noteRepository,
    required this._clock,
  });

  /// Search lookback/lookahead span for calendar events, holidays, and birthdays.
  static const int searchYearsPast = 2;
  static const int searchYearsFuture = 2;

  /// Maximum occurrences returned per recurring event series so high-frequency
  /// recurrences (e.g. daily) stay concise while keeping past & future context.
  static const int maxPastOccurrencesPerSeries = 2;
  static const int maxFutureOccurrencesPerSeries = 4;

  final CalendarRepository _calendarRepository;
  final TaskRepository _taskRepository;
  final NoteRepository _noteRepository;
  final Clock _clock;

  /// Executes an accent- and case-insensitive unified search across all 3 modules.
  Future<UnifiedSearchResult> search(
    String rawQuery, {
    AppSettings settings = const AppSettings(),
  }) async {
    final trimmed = rawQuery.trim();
    final tokens = SearchTextNormalizer.tokenize(trimmed);
    if (tokens.isEmpty) {
      return UnifiedSearchResult.empty(trimmed);
    }

    final now = _clock.now().toUtc();
    final rangeStart = DateTime.utc(now.year - searchYearsPast, now.month, 1);
    final rangeEnd = DateTime.utc(now.year + searchYearsFuture, now.month, 1);

    final calendarFilter = CalendarItemsFilter(
      showIgnoredEvents: true,
      showTasks: false,
      showNotes: false,
      showHolidays: settings.holidaysEnabled,
      holidayCountryCode: settings.holidayCountryCode,
      showContactBirthdays: settings.contactsSyncEnabled,
    );

    final results = await Future.wait<Object>(<Future<Object>>[
      _takeFirst(
        _calendarRepository.watchCalendarItems(
          rangeStart,
          rangeEnd,
          filter: calendarFilter,
        ),
      ),
      _takeFirst(_taskRepository.watchAllTasks()),
      _taskRepository.getTaskLists(),
      _takeFirst(_noteRepository.watchAllNotes(includeArchived: false)),
      _noteRepository.getFolders(),
    ]);

    final calendarItems = results[0] as List<CalendarItem>;
    final tasks = results[1] as List<TaskItem>;
    final taskLists = results[2] as List<TaskList>;
    final notes = results[3] as List<NoteItem>;
    final folders = results[4] as List<NoteFolder>;

    final eventHits = _searchEvents(
      items: calendarItems,
      tokens: tokens,
      nowUtc: now,
    );
    final taskHits = _searchTasks(
      tasks: tasks,
      taskLists: taskLists,
      tokens: tokens,
    );
    final noteHits = _searchNotes(
      notes: notes,
      folders: folders,
      tokens: tokens,
    );

    return UnifiedSearchResult(
      query: trimmed,
      events: eventHits,
      tasks: taskHits,
      notes: noteHits,
    );
  }

  /// Loads upcoming events, open tasks, and recent notes for the pre-query screen.
  Future<UnifiedSearchResult> loadUpcomingPreview({
    AppSettings settings = const AppSettings(),
    int maxPerTab = 10,
  }) async {
    final now = _clock.now().toUtc();
    final startOfTodayUtc = DateTime.utc(now.year, now.month, now.day);
    final previewEnd = startOfTodayUtc.add(const Duration(days: 60));

    final calendarFilter = CalendarItemsFilter(
      showIgnoredEvents: settings.showIgnoredEvents,
      showTasks: false,
      showNotes: false,
      showHolidays: settings.holidaysEnabled,
      holidayCountryCode: settings.holidayCountryCode,
      showContactBirthdays: settings.contactsSyncEnabled,
    );

    final results = await Future.wait<Object>(<Future<Object>>[
      _takeFirst(
        _calendarRepository.watchCalendarItems(
          startOfTodayUtc,
          previewEnd,
          filter: calendarFilter,
        ),
      ),
      _takeFirst(_taskRepository.watchAllTasks()),
      _taskRepository.getTaskLists(),
      _takeFirst(_noteRepository.watchAllNotes(includeArchived: false)),
      _noteRepository.getFolders(),
    ]);

    final calendarItems = results[0] as List<CalendarItem>;
    final tasks = results[1] as List<TaskItem>;
    final taskLists = results[2] as List<TaskList>;
    final notes = results[3] as List<NoteItem>;
    final folders = results[4] as List<NoteFolder>;

    final listById = <String, TaskList>{for (final l in taskLists) l.id: l};
    final folderById = <String, NoteFolder>{for (final f in folders) f.id: f};

    // Upcoming events (deduplicated, sorted chronologically).
    final seenEvents = <String>{};
    final upcomingEvents = <EventSearchHit>[];
    for (final item in calendarItems) {
      if (item is TaskCalendarItem || item is NoteReminderCalendarItem) {
        continue;
      }
      if (!seenEvents.add(item.id)) {
        continue;
      }
      if (item.endAt.toUtc().isBefore(startOfTodayUtc)) {
        continue;
      }
      upcomingEvents.add(EventSearchHit(item: item, relevanceScore: 1));
    }
    upcomingEvents.sort((a, b) => a.startAt.compareTo(b.startAt));

    // Open tasks sorted by due date ascending (nulls last), then updatedAt desc.
    final openTasks = tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) {
        final cmp = _compareNullableDateAsc(a.dueAt, b.dueAt);
        if (cmp != 0) {
          return cmp;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    final taskPreview = openTasks.take(maxPerTab).map((task) {
      final list = task.listId != null ? listById[task.listId!] : null;
      return TaskSearchHit(
        task: task,
        relevanceScore: 1,
        listName: list?.name,
        listColorHex: list?.colorHex,
      );
    }).toList();

    // Recent notes (pinned first, then updatedAt desc).
    final sortedNotes = List<NoteItem>.of(notes)
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    final notePreview = sortedNotes.take(maxPerTab).map((note) {
      final folder = note.folderId != null ? folderById[note.folderId!] : null;
      return NoteSearchHit(
        note: note,
        relevanceScore: 1,
        folderName: folder?.name,
      );
    }).toList();

    return UnifiedSearchResult(
      query: '',
      events: upcomingEvents.take(maxPerTab).toList(),
      tasks: taskPreview,
      notes: notePreview,
    );
  }

  List<EventSearchHit> _searchEvents({
    required List<CalendarItem> items,
    required List<String> tokens,
    required DateTime nowUtc,
  }) {
    final seenIds = <String>{};
    final rawMatches = <EventSearchHit>[];

    for (final item in items) {
      if (item is TaskCalendarItem || item is NoteReminderCalendarItem) {
        continue;
      }
      if (!seenIds.add(item.id)) {
        continue;
      }

      final scored = _scoreCalendarItem(item, tokens);
      if (scored == null) {
        continue;
      }
      rawMatches.add(scored);
    }

    // Limit repeated occurrences of a single recurring series while retaining
    // nearest past & future occurrences.
    final bySeries = <String, List<EventSearchHit>>{};
    final nonRecurring = <EventSearchHit>[];
    for (final hit in rawMatches) {
      final item = hit.item;
      if (item is EventCalendarItem && item.event.isRecurring) {
        bySeries.putIfAbsent(item.event.id, () => <EventSearchHit>[]).add(hit);
      } else {
        nonRecurring.add(hit);
      }
    }

    final bounded = <EventSearchHit>[...nonRecurring];
    for (final seriesHits in bySeries.values) {
      seriesHits.sort((a, b) => a.startAt.compareTo(b.startAt));
      final past = seriesHits
          .where((h) => h.startAt.toUtc().isBefore(nowUtc))
          .toList();
      final future = seriesHits
          .where((h) => !h.startAt.toUtc().isBefore(nowUtc))
          .toList();

      if (past.length > maxPastOccurrencesPerSeries) {
        bounded.addAll(past.sublist(past.length - maxPastOccurrencesPerSeries));
      } else {
        bounded.addAll(past);
      }
      bounded.addAll(future.take(maxFutureOccurrencesPerSeries));
    }

    // Sort chronologically for Agenda-style date grouping, breaking ties by
    // relevance score descending then normalized title.
    bounded.sort((a, b) {
      final dateCmp = a.startAt.compareTo(b.startAt);
      if (dateCmp != 0) {
        return dateCmp;
      }
      final scoreCmp = b.relevanceScore.compareTo(a.relevanceScore);
      if (scoreCmp != 0) {
        return scoreCmp;
      }
      return SearchTextNormalizer.normalize(a.item.title)
          .compareTo(SearchTextNormalizer.normalize(b.item.title));
    });

    return bounded;
  }

  EventSearchHit? _scoreCalendarItem(CalendarItem item, List<String> tokens) {
    switch (item) {
      case EventCalendarItem(:final event, :final calendarName):
        final normTitle = SearchTextNormalizer.normalize(event.title);
        final normLocation = SearchTextNormalizer.normalize(
          event.location ?? '',
        );
        final normDescription = SearchTextNormalizer.normalize(
          event.description ?? '',
        );
        final attendeeStrings = event.attendees
            .map((a) => '${a.name ?? ''} ${a.email ?? ''}'.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        final normAttendees = attendeeStrings
            .map(SearchTextNormalizer.normalize)
            .join(' ');
        final normCalendar = SearchTextNormalizer.normalize(calendarName);

        final combined =
            '$normTitle $normLocation $normDescription $normAttendees $normCalendar';
        if (!_matchesAllTokens(combined, tokens)) {
          return null;
        }

        var score = 0;
        String? matchedContext;
        for (final token in tokens) {
          if (normTitle == token) {
            score += 120;
          } else if (normTitle.startsWith(token)) {
            score += 90;
          } else if (normTitle.contains(token)) {
            score += 60;
          }
          if (normLocation.contains(token)) {
            score += 35;
            matchedContext ??= event.location;
          }
          if (normAttendees.contains(token)) {
            score += 30;
            matchedContext ??= _firstMatchingAttendee(attendeeStrings, token);
          }
          if (normDescription.contains(token)) {
            score += 20;
            matchedContext ??= event.description;
          }
          if (normCalendar.contains(token)) {
            score += 10;
          }
        }
        return EventSearchHit(
          item: item,
          relevanceScore: score,
          matchedContext: matchedContext,
        );

      case HolidayCalendarItem(:final title):
        final normTitle = SearchTextNormalizer.normalize(title);
        if (!_matchesAllTokens(normTitle, tokens)) {
          return null;
        }
        final score = _scoreField(normTitle, tokens, baseWeight: 55);
        return EventSearchHit(item: item, relevanceScore: score);

      case ContactBirthdayCalendarItem(:final title, :final contactName):
        final normTitle = SearchTextNormalizer.normalize(title);
        final normName = SearchTextNormalizer.normalize(contactName);
        if (!_matchesAllTokens('$normTitle $normName', tokens)) {
          return null;
        }
        final score =
            _scoreField(normName, tokens, baseWeight: 70) +
            _scoreField(normTitle, tokens, baseWeight: 40);
        return EventSearchHit(item: item, relevanceScore: score);

      case TaskCalendarItem() || NoteReminderCalendarItem():
        return null;
    }
  }

  List<TaskSearchHit> _searchTasks({
    required List<TaskItem> tasks,
    required List<TaskList> taskLists,
    required List<String> tokens,
  }) {
    final listById = <String, TaskList>{for (final l in taskLists) l.id: l};
    final seenIds = <String>{};
    final hits = <TaskSearchHit>[];

    for (final task in tasks) {
      if (!seenIds.add(task.id)) {
        continue;
      }
      final list = task.listId != null ? listById[task.listId!] : null;
      final normTitle = SearchTextNormalizer.normalize(task.title);
      final normDesc = SearchTextNormalizer.normalize(task.description ?? '');
      final normList = SearchTextNormalizer.normalize(list?.name ?? '');
      final normSubtasks = task.subtasks
          .map((s) => SearchTextNormalizer.normalize(s.title))
          .toList();

      final combined =
          '$normTitle $normDesc $normList ${normSubtasks.join(' ')}';
      if (!_matchesAllTokens(combined, tokens)) {
        continue;
      }

      var score = 0;
      String? matchedSubtaskTitle;
      for (final token in tokens) {
        if (normTitle == token) {
          score += 120;
        } else if (normTitle.startsWith(token)) {
          score += 90;
        } else if (normTitle.contains(token)) {
          score += 60;
        }
        if (normDesc.contains(token)) {
          score += 25;
        }
        if (normList.contains(token)) {
          score += 20;
        }
        for (var i = 0; i < task.subtasks.length; i++) {
          if (normSubtasks[i].contains(token)) {
            score += 35;
            matchedSubtaskTitle ??= task.subtasks[i].title;
            break;
          }
        }
      }

      hits.add(
        TaskSearchHit(
          task: task,
          relevanceScore: score,
          listName: list?.name,
          listColorHex: list?.colorHex,
          matchedSubtaskTitle: matchedSubtaskTitle,
        ),
      );
    }

    hits.sort((a, b) {
      final scoreCmp = b.relevanceScore.compareTo(a.relevanceScore);
      if (scoreCmp != 0) {
        return scoreCmp;
      }
      if (a.task.isCompleted != b.task.isCompleted) {
        return a.task.isCompleted ? 1 : -1;
      }
      final dueCmp = _compareNullableDateAsc(a.task.dueAt, b.task.dueAt);
      if (dueCmp != 0) {
        return dueCmp;
      }
      return SearchTextNormalizer.normalize(a.task.title)
          .compareTo(SearchTextNormalizer.normalize(b.task.title));
    });

    return hits;
  }

  List<NoteSearchHit> _searchNotes({
    required List<NoteItem> notes,
    required List<NoteFolder> folders,
    required List<String> tokens,
  }) {
    final folderById = <String, NoteFolder>{for (final f in folders) f.id: f};
    final seenIds = <String>{};
    final hits = <NoteSearchHit>[];

    for (final note in notes) {
      if (note.isArchived || !seenIds.add(note.id)) {
        continue;
      }
      final folder = note.folderId != null ? folderById[note.folderId!] : null;
      final normTitle = SearchTextNormalizer.normalize(note.title);
      final normPlain = SearchTextNormalizer.normalize(note.plainText);
      final normFolder = SearchTextNormalizer.normalize(folder?.name ?? '');
      final normTags = note.tags
          .map((t) => SearchTextNormalizer.normalize(t.name))
          .join(' ');

      final combined = '$normTitle $normPlain $normFolder $normTags';
      if (!_matchesAllTokens(combined, tokens)) {
        continue;
      }

      var score = 0;
      for (final token in tokens) {
        if (normTitle == token) {
          score += 120;
        } else if (normTitle.startsWith(token)) {
          score += 90;
        } else if (normTitle.contains(token)) {
          score += 60;
        }
        if (normTags.contains(token)) {
          score += 40;
        }
        if (normFolder.contains(token)) {
          score += 30;
        }
        if (normPlain.contains(token)) {
          score += 25;
        }
      }

      hits.add(
        NoteSearchHit(
          note: note,
          relevanceScore: score,
          folderName: folder?.name,
        ),
      );
    }

    hits.sort((a, b) {
      final scoreCmp = b.relevanceScore.compareTo(a.relevanceScore);
      if (scoreCmp != 0) {
        return scoreCmp;
      }
      if (a.note.isPinned != b.note.isPinned) {
        return a.note.isPinned ? -1 : 1;
      }
      return b.note.updatedAt.compareTo(a.note.updatedAt);
    });

    return hits;
  }

  static bool _matchesAllTokens(
    String normalizedHaystack,
    List<String> tokens,
  ) {
    for (final token in tokens) {
      if (!normalizedHaystack.contains(token)) {
        return false;
      }
    }
    return true;
  }

  static int _scoreField(
    String normalizedField,
    List<String> tokens, {
    required int baseWeight,
  }) {
    var score = 0;
    for (final token in tokens) {
      if (normalizedField == token) {
        score += baseWeight * 2;
      } else if (normalizedField.startsWith(token)) {
        score += (baseWeight * 1.5).round();
      } else if (normalizedField.contains(token)) {
        score += baseWeight;
      }
    }
    return score;
  }

  static String? _firstMatchingAttendee(
    List<String> attendeeStrings,
    String token,
  ) {
    for (final raw in attendeeStrings) {
      if (SearchTextNormalizer.normalize(raw).contains(token)) {
        return raw;
      }
    }
    return null;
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

  /// Resolves immediately upon receiving the first stream emission and cancels
  /// the subscription asynchronously without blocking the caller on `onCancel`.
  static Future<T> _takeFirst<T>(Stream<T> stream) {
    final completer = Completer<T>();
    late final StreamSubscription<T> subscription;
    subscription = stream.listen(
      (value) {
        if (!completer.isCompleted) {
          completer.complete(value);
        }
        unawaited(subscription.cancel());
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
        unawaited(subscription.cancel());
      },
      onDone: () {
        if (!completer.isCompleted) {
          completer.completeError(StateError('Stream closed without value'));
        }
      },
    );
    return completer.future;
  }
}
