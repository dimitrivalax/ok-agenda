// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [UnifiedSearchUseCase] wired to Calendar, Tasks, Notes, and Clock.

@ProviderFor(unifiedSearchUseCase)
final unifiedSearchUseCaseProvider = UnifiedSearchUseCaseProvider._();

/// Provides the [UnifiedSearchUseCase] wired to Calendar, Tasks, Notes, and Clock.

final class UnifiedSearchUseCaseProvider
    extends
        $FunctionalProvider<
          UnifiedSearchUseCase,
          UnifiedSearchUseCase,
          UnifiedSearchUseCase
        >
    with $Provider<UnifiedSearchUseCase> {
  /// Provides the [UnifiedSearchUseCase] wired to Calendar, Tasks, Notes, and Clock.
  UnifiedSearchUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unifiedSearchUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unifiedSearchUseCaseHash();

  @$internal
  @override
  $ProviderElement<UnifiedSearchUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UnifiedSearchUseCase create(Ref ref) {
    return unifiedSearchUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UnifiedSearchUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UnifiedSearchUseCase>(value),
    );
  }
}

String _$unifiedSearchUseCaseHash() =>
    r'6495ae96a2bd9a9a30fe6d98fe10e2b7caf1e58b';

/// Session-persistent list of the last 5 recent search queries
/// (`09-SPEC-TRANSVERSAL.md` section 1.2).

@ProviderFor(RecentSearches)
final recentSearchesProvider = RecentSearchesProvider._();

/// Session-persistent list of the last 5 recent search queries
/// (`09-SPEC-TRANSVERSAL.md` section 1.2).
final class RecentSearchesProvider
    extends $NotifierProvider<RecentSearches, List<String>> {
  /// Session-persistent list of the last 5 recent search queries
  /// (`09-SPEC-TRANSVERSAL.md` section 1.2).
  RecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesHash();

  @$internal
  @override
  RecentSearches create() => RecentSearches();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$recentSearchesHash() => r'6b0ccda00e84eaf9ac7701d318e1c1568a64e28f';

/// Session-persistent list of the last 5 recent search queries
/// (`09-SPEC-TRANSVERSAL.md` section 1.2).

abstract class _$RecentSearches extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Controller for `/search` handling 200 ms debounced search execution,
/// tab switching, recent search recording, and upcoming preview hydration.

@ProviderFor(SearchController)
final searchControllerProvider = SearchControllerFamily._();

/// Controller for `/search` handling 200 ms debounced search execution,
/// tab switching, recent search recording, and upcoming preview hydration.
final class SearchControllerProvider
    extends $NotifierProvider<SearchController, SearchUiState> {
  /// Controller for `/search` handling 200 ms debounced search execution,
  /// tab switching, recent search recording, and upcoming preview hydration.
  SearchControllerProvider._({
    required SearchControllerFamily super.from,
    required SearchTab super.argument,
  }) : super(
         retry: null,
         name: r'searchControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchControllerHash();

  @override
  String toString() {
    return r'searchControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SearchController create() => SearchController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SearchControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchControllerHash() => r'68e50037710262553e7c79a490de7c9662691766';

/// Controller for `/search` handling 200 ms debounced search execution,
/// tab switching, recent search recording, and upcoming preview hydration.

final class SearchControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          SearchController,
          SearchUiState,
          SearchUiState,
          SearchUiState,
          SearchTab
        > {
  SearchControllerFamily._()
    : super(
        retry: null,
        name: r'searchControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Controller for `/search` handling 200 ms debounced search execution,
  /// tab switching, recent search recording, and upcoming preview hydration.

  SearchControllerProvider call(SearchTab initialTab) =>
      SearchControllerProvider._(argument: initialTab, from: this);

  @override
  String toString() => r'searchControllerProvider';
}

/// Controller for `/search` handling 200 ms debounced search execution,
/// tab switching, recent search recording, and upcoming preview hydration.

abstract class _$SearchController extends $Notifier<SearchUiState> {
  late final _$args = ref.$arg as SearchTab;
  SearchTab get initialTab => _$args;

  SearchUiState build(SearchTab initialTab);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchUiState, SearchUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchUiState, SearchUiState>,
              SearchUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
