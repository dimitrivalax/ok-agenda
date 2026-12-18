// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Session-persistent controller managing the active Calendar view, date selection,
/// Month drawer state, Agenda pagination window, and inline calendar actions.

@ProviderFor(CalendarController)
final calendarControllerProvider = CalendarControllerProvider._();

/// Session-persistent controller managing the active Calendar view, date selection,
/// Month drawer state, Agenda pagination window, and inline calendar actions.
final class CalendarControllerProvider
    extends $NotifierProvider<CalendarController, CalendarUiState> {
  /// Session-persistent controller managing the active Calendar view, date selection,
  /// Month drawer state, Agenda pagination window, and inline calendar actions.
  CalendarControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarControllerHash();

  @$internal
  @override
  CalendarController create() => CalendarController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarUiState>(value),
    );
  }
}

String _$calendarControllerHash() =>
    r'7383c7d085799307b63e63f7e48f6c3379846ea9';

/// Session-persistent controller managing the active Calendar view, date selection,
/// Month drawer state, Agenda pagination window, and inline calendar actions.

abstract class _$CalendarController extends $Notifier<CalendarUiState> {
  CalendarUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CalendarUiState, CalendarUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CalendarUiState, CalendarUiState>,
              CalendarUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Reactive stream of all local and native [CalendarAccount]s.

@ProviderFor(calendarAccounts)
final calendarAccountsProvider = CalendarAccountsProvider._();

/// Reactive stream of all local and native [CalendarAccount]s.

final class CalendarAccountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CalendarAccount>>,
          List<CalendarAccount>,
          Stream<List<CalendarAccount>>
        >
    with
        $FutureModifier<List<CalendarAccount>>,
        $StreamProvider<List<CalendarAccount>> {
  /// Reactive stream of all local and native [CalendarAccount]s.
  CalendarAccountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarAccountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarAccountsHash();

  @$internal
  @override
  $StreamProviderElement<List<CalendarAccount>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CalendarAccount>> create(Ref ref) {
    return calendarAccounts(ref);
  }
}

String _$calendarAccountsHash() => r'b75ff58a4b299eced437a8000d81f637f6feff94';

/// Active [CalendarItemsFilter] derived from persisted [AppSettings].

@ProviderFor(calendarItemsFilter)
final calendarItemsFilterProvider = CalendarItemsFilterProvider._();

/// Active [CalendarItemsFilter] derived from persisted [AppSettings].

final class CalendarItemsFilterProvider
    extends
        $FunctionalProvider<
          CalendarItemsFilter,
          CalendarItemsFilter,
          CalendarItemsFilter
        >
    with $Provider<CalendarItemsFilter> {
  /// Active [CalendarItemsFilter] derived from persisted [AppSettings].
  CalendarItemsFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarItemsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarItemsFilterHash();

  @$internal
  @override
  $ProviderElement<CalendarItemsFilter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CalendarItemsFilter create(Ref ref) {
    return calendarItemsFilter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarItemsFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarItemsFilter>(value),
    );
  }
}

String _$calendarItemsFilterHash() =>
    r'42224f7c2d466baf0b8a056b5dc72245cc12be9c';

/// Reactive stream of unified [CalendarItem]s for a given [CalendarDateRange].

@ProviderFor(calendarItemsForRange)
final calendarItemsForRangeProvider = CalendarItemsForRangeFamily._();

/// Reactive stream of unified [CalendarItem]s for a given [CalendarDateRange].

final class CalendarItemsForRangeProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CalendarItem>>,
          List<CalendarItem>,
          Stream<List<CalendarItem>>
        >
    with
        $FutureModifier<List<CalendarItem>>,
        $StreamProvider<List<CalendarItem>> {
  /// Reactive stream of unified [CalendarItem]s for a given [CalendarDateRange].
  CalendarItemsForRangeProvider._({
    required CalendarItemsForRangeFamily super.from,
    required CalendarDateRange super.argument,
  }) : super(
         retry: null,
         name: r'calendarItemsForRangeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calendarItemsForRangeHash();

  @override
  String toString() {
    return r'calendarItemsForRangeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<CalendarItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CalendarItem>> create(Ref ref) {
    final argument = this.argument as CalendarDateRange;
    return calendarItemsForRange(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarItemsForRangeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calendarItemsForRangeHash() =>
    r'd430fb3f6086b4b0f9c0ea94a99a22fceb0aa261';

/// Reactive stream of unified [CalendarItem]s for a given [CalendarDateRange].

final class CalendarItemsForRangeFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<CalendarItem>>,
          CalendarDateRange
        > {
  CalendarItemsForRangeFamily._()
    : super(
        retry: null,
        name: r'calendarItemsForRangeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reactive stream of unified [CalendarItem]s for a given [CalendarDateRange].

  CalendarItemsForRangeProvider call(CalendarDateRange range) =>
      CalendarItemsForRangeProvider._(argument: range, from: this);

  @override
  String toString() => r'calendarItemsForRangeProvider';
}

/// Device IANA timezone identifier resolved asynchronously for locked-timezone display.

@ProviderFor(deviceTimezoneId)
final deviceTimezoneIdProvider = DeviceTimezoneIdProvider._();

/// Device IANA timezone identifier resolved asynchronously for locked-timezone display.

final class DeviceTimezoneIdProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// Device IANA timezone identifier resolved asynchronously for locked-timezone display.
  DeviceTimezoneIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceTimezoneIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceTimezoneIdHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return deviceTimezoneId(ref);
  }
}

String _$deviceTimezoneIdHash() => r'fe267e76081bb4f6d79614582b837d446febc51b';
