// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_day_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Controller for `/my-day` day switching (Today ↔ Tomorrow) and inline task actions.

@ProviderFor(MyDayController)
final myDayControllerProvider = MyDayControllerProvider._();

/// Controller for `/my-day` day switching (Today ↔ Tomorrow) and inline task actions.
final class MyDayControllerProvider
    extends $NotifierProvider<MyDayController, MyDayUiState> {
  /// Controller for `/my-day` day switching (Today ↔ Tomorrow) and inline task actions.
  MyDayControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myDayControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myDayControllerHash();

  @$internal
  @override
  MyDayController create() => MyDayController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MyDayUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MyDayUiState>(value),
    );
  }
}

String _$myDayControllerHash() => r'd2f633a73407b30a58a727f3260d361d731932cb';

/// Controller for `/my-day` day switching (Today ↔ Tomorrow) and inline task actions.

abstract class _$MyDayController extends $Notifier<MyDayUiState> {
  MyDayUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MyDayUiState, MyDayUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MyDayUiState, MyDayUiState>,
              MyDayUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Async controller managing Open-Meteo weather loading, manual refresh,
/// GPS permission prompts, and manual city selection.

@ProviderFor(WeatherController)
final weatherControllerProvider = WeatherControllerProvider._();

/// Async controller managing Open-Meteo weather loading, manual refresh,
/// GPS permission prompts, and manual city selection.
final class WeatherControllerProvider
    extends $AsyncNotifierProvider<WeatherController, WeatherState> {
  /// Async controller managing Open-Meteo weather loading, manual refresh,
  /// GPS permission prompts, and manual city selection.
  WeatherControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherControllerHash();

  @$internal
  @override
  WeatherController create() => WeatherController();
}

String _$weatherControllerHash() => r'7708348efc1aeabbc1cb448ebbfd3ad6ce46de6b';

/// Async controller managing Open-Meteo weather loading, manual refresh,
/// GPS permission prompts, and manual city selection.

abstract class _$WeatherController extends $AsyncNotifier<WeatherState> {
  FutureOr<WeatherState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<WeatherState>, WeatherState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WeatherState>, WeatherState>,
              AsyncValue<WeatherState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Reactive [MyDayAgenda] stream for `today + dayOffset` (`0` = today, `1` = tomorrow).

@ProviderFor(myDayAgendaForOffset)
final myDayAgendaForOffsetProvider = MyDayAgendaForOffsetFamily._();

/// Reactive [MyDayAgenda] stream for `today + dayOffset` (`0` = today, `1` = tomorrow).

final class MyDayAgendaForOffsetProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyDayAgenda>,
          MyDayAgenda,
          Stream<MyDayAgenda>
        >
    with $FutureModifier<MyDayAgenda>, $StreamProvider<MyDayAgenda> {
  /// Reactive [MyDayAgenda] stream for `today + dayOffset` (`0` = today, `1` = tomorrow).
  MyDayAgendaForOffsetProvider._({
    required MyDayAgendaForOffsetFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'myDayAgendaForOffsetProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myDayAgendaForOffsetHash();

  @override
  String toString() {
    return r'myDayAgendaForOffsetProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<MyDayAgenda> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<MyDayAgenda> create(Ref ref) {
    final argument = this.argument as int;
    return myDayAgendaForOffset(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyDayAgendaForOffsetProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myDayAgendaForOffsetHash() =>
    r'308ede08a2c585840fc059e5c5e3cd891e59f39b';

/// Reactive [MyDayAgenda] stream for `today + dayOffset` (`0` = today, `1` = tomorrow).

final class MyDayAgendaForOffsetFamily extends $Family
    with $FunctionalFamilyOverride<Stream<MyDayAgenda>, int> {
  MyDayAgendaForOffsetFamily._()
    : super(
        retry: null,
        name: r'myDayAgendaForOffsetProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reactive [MyDayAgenda] stream for `today + dayOffset` (`0` = today, `1` = tomorrow).

  MyDayAgendaForOffsetProvider call(int dayOffset) =>
      MyDayAgendaForOffsetProvider._(argument: dayOffset, from: this);

  @override
  String toString() => r'myDayAgendaForOffsetProvider';
}
