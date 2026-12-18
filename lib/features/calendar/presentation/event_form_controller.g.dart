// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Controller managing the state, validation, date invariants, media lifecycle,
/// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).

@ProviderFor(EventFormController)
final eventFormControllerProvider = EventFormControllerFamily._();

/// Controller managing the state, validation, date invariants, media lifecycle,
/// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).
final class EventFormControllerProvider
    extends $NotifierProvider<EventFormController, EventFormState> {
  /// Controller managing the state, validation, date invariants, media lifecycle,
  /// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).
  EventFormControllerProvider._({
    required EventFormControllerFamily super.from,
    required EventFormArgs super.argument,
  }) : super(
         retry: null,
         name: r'eventFormControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventFormControllerHash();

  @override
  String toString() {
    return r'eventFormControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EventFormController create() => EventFormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventFormState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EventFormControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventFormControllerHash() =>
    r'68b3824a7d76421fb684614e2cae0e6cd923c565';

/// Controller managing the state, validation, date invariants, media lifecycle,
/// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).

final class EventFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          EventFormController,
          EventFormState,
          EventFormState,
          EventFormState,
          EventFormArgs
        > {
  EventFormControllerFamily._()
    : super(
        retry: null,
        name: r'eventFormControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Controller managing the state, validation, date invariants, media lifecycle,
  /// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).

  EventFormControllerProvider call(EventFormArgs args) =>
      EventFormControllerProvider._(argument: args, from: this);

  @override
  String toString() => r'eventFormControllerProvider';
}

/// Controller managing the state, validation, date invariants, media lifecycle,
/// and persistence of `EventFormSheet` (`/event/new` and `/event/:id/edit`).

abstract class _$EventFormController extends $Notifier<EventFormState> {
  late final _$args = ref.$arg as EventFormArgs;
  EventFormArgs get args => _$args;

  EventFormState build(EventFormArgs args);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EventFormState, EventFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EventFormState, EventFormState>,
              EventFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
