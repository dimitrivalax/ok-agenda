// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/notes/data/note_providers.dart';
import 'package:ok_agenda/features/search/domain/search_models.dart';
import 'package:ok_agenda/features/search/domain/text_normalizer.dart';
import 'package:ok_agenda/features/search/domain/unified_search_use_case.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_controller.g.dart';

/// Provides the [UnifiedSearchUseCase] wired to Calendar, Tasks, Notes, and Clock.
@Riverpod(keepAlive: true)
UnifiedSearchUseCase unifiedSearchUseCase(Ref ref) {
  return UnifiedSearchUseCase(
    calendarRepository: ref.watch(calendarRepositoryProvider),
    taskRepository: ref.watch(taskRepositoryProvider),
    noteRepository: ref.watch(noteRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
}

/// Session-persistent list of the last 5 recent search queries
/// (`09-SPEC-TRANSVERSAL.md` section 1.2).
@Riverpod(keepAlive: true)
class RecentSearches extends _$RecentSearches {
  static const int maxRecentCount = 5;

  @override
  List<String> build() => const <String>[];

  /// Prepends [rawQuery] (deduplicated case- & accent-insensitively), capped at 5.
  void add(String rawQuery) {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final normalizedNew = SearchTextNormalizer.normalize(trimmed);
    final updated = <String>[
      trimmed,
      ...state.where(
        (existing) => SearchTextNormalizer.normalize(existing) != normalizedNew,
      ),
    ];
    state = List<String>.unmodifiable(updated.take(maxRecentCount));
  }

  /// Removes a single recent query.
  void remove(String query) {
    state = List<String>.unmodifiable(
      state.where((existing) => existing != query),
    );
  }

  /// Clears all recent search history.
  void clear() {
    state = const <String>[];
  }
}

/// Immutable UI state for [SearchScreen].
final class SearchUiState {
  const SearchUiState({
    required this.selectedTab,
    this.query = '',
    this.debouncedQuery = '',
    this.isSearching = false,
    this.results = const UnifiedSearchResult.empty(),
    this.upcomingPreview = const UnifiedSearchResult.empty(),
    this.isLoadingPreview = true,
  });

  final SearchTab selectedTab;
  final String query;
  final String debouncedQuery;
  final bool isSearching;
  final UnifiedSearchResult results;
  final UnifiedSearchResult upcomingPreview;
  final bool isLoadingPreview;

  bool get hasActiveQuery => query.trim().isNotEmpty;

  SearchUiState copyWith({
    SearchTab? selectedTab,
    String? query,
    String? debouncedQuery,
    bool? isSearching,
    UnifiedSearchResult? results,
    UnifiedSearchResult? upcomingPreview,
    bool? isLoadingPreview,
  }) {
    return SearchUiState(
      selectedTab: selectedTab ?? this.selectedTab,
      query: query ?? this.query,
      debouncedQuery: debouncedQuery ?? this.debouncedQuery,
      isSearching: isSearching ?? this.isSearching,
      results: results ?? this.results,
      upcomingPreview: upcomingPreview ?? this.upcomingPreview,
      isLoadingPreview: isLoadingPreview ?? this.isLoadingPreview,
    );
  }
}

/// Controller for `/search` handling 200 ms debounced search execution,
/// tab switching, recent search recording, and upcoming preview hydration.
@riverpod
class SearchController extends _$SearchController {
  /// Required debounce duration (`09-SPEC-TRANSVERSAL.md` section 1.2).
  static const Duration debounceDuration = Duration(milliseconds: 200);

  Timer? _debounceTimer;
  int _requestSequence = 0;

  @override
  SearchUiState build(SearchTab initialTab) {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    unawaited(_loadUpcomingPreview());
    return SearchUiState(selectedTab: initialTab);
  }

  void setSelectedTab(SearchTab tab) {
    if (state.selectedTab == tab) {
      return;
    }
    state = state.copyWith(selectedTab: tab);
  }

  /// Updates the raw input text and schedules a 200 ms debounced search.
  void onQueryChanged(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _requestSequence++;
      state = state.copyWith(
        query: value,
        debouncedQuery: '',
        isSearching: false,
        results: const UnifiedSearchResult.empty(),
      );
      return;
    }

    state = state.copyWith(query: value);
    _debounceTimer = Timer(debounceDuration, () {
      unawaited(_executeSearch(trimmed));
    });
  }

  /// Immediately runs search for [value] (e.g. on keyboard submit or recent chip tap)
  /// and saves it to [recentSearchesProvider].
  Future<void> submitQuery(String value) async {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      clearQuery();
      return;
    }
    ref.read(recentSearchesProvider.notifier).add(trimmed);
    state = state.copyWith(query: trimmed, isSearching: true);
    await _executeSearch(trimmed);
  }

  /// Records the current query in recent searches (e.g. when tapping a result).
  void recordCurrentQueryAsRecent() {
    final trimmed = state.query.trim();
    if (trimmed.isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).add(trimmed);
    }
  }

  /// Clears the search input and resets results back to the pre-query state.
  void clearQuery() {
    _debounceTimer?.cancel();
    _requestSequence++;
    state = state.copyWith(
      query: '',
      debouncedQuery: '',
      isSearching: false,
      results: const UnifiedSearchResult.empty(),
    );
  }

  Future<void> _executeSearch(String query) async {
    final seq = ++_requestSequence;
    if (state.debouncedQuery.isEmpty) {
      state = state.copyWith(isSearching: true);
    }
    final useCase = ref.read(unifiedSearchUseCaseProvider);
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();

    try {
      final result = await useCase.search(query, settings: settings);
      if (!ref.mounted || seq != _requestSequence) {
        return;
      }
      state = state.copyWith(
        debouncedQuery: query,
        isSearching: false,
        results: result,
      );
    } catch (_) {
      if (!ref.mounted || seq != _requestSequence) {
        return;
      }
      state = state.copyWith(
        debouncedQuery: query,
        isSearching: false,
        results: UnifiedSearchResult.empty(query),
      );
    }
  }

  Future<void> _loadUpcomingPreview() async {
    final useCase = ref.read(unifiedSearchUseCaseProvider);
    final settings =
        ref.read(appSettingsProvider).asData?.value ?? const AppSettings();
    try {
      final preview = await useCase.loadUpcomingPreview(settings: settings);
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(upcomingPreview: preview, isLoadingPreview: false);
    } catch (_) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(isLoadingPreview: false);
    }
  }
}
