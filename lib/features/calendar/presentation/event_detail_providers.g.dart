// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_detail_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reactive stream of a single [CalendarEvent] by ID for `EventDetailScreen`.

@ProviderFor(eventDetail)
final eventDetailProvider = EventDetailFamily._();

/// Reactive stream of a single [CalendarEvent] by ID for `EventDetailScreen`.

final class EventDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<CalendarEvent?>,
          CalendarEvent?,
          Stream<CalendarEvent?>
        >
    with $FutureModifier<CalendarEvent?>, $StreamProvider<CalendarEvent?> {
  /// Reactive stream of a single [CalendarEvent] by ID for `EventDetailScreen`.
  EventDetailProvider._({
    required EventDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'eventDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventDetailHash();

  @override
  String toString() {
    return r'eventDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<CalendarEvent?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<CalendarEvent?> create(Ref ref) {
    final argument = this.argument as String;
    return eventDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EventDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventDetailHash() => r'3fe1c110af7be7646e4b7dad51a4b86b3107a840';

/// Reactive stream of a single [CalendarEvent] by ID for `EventDetailScreen`.

final class EventDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<CalendarEvent?>, String> {
  EventDetailFamily._()
    : super(
        retry: null,
        name: r'eventDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reactive stream of a single [CalendarEvent] by ID for `EventDetailScreen`.

  EventDetailProvider call(String eventId) =>
      EventDetailProvider._(argument: eventId, from: this);

  @override
  String toString() => r'eventDetailProvider';
}

/// Reactive stream of non-archived notes linked to [eventId] (`notes.linked_event_id`).

@ProviderFor(linkedNotesForEvent)
final linkedNotesForEventProvider = LinkedNotesForEventFamily._();

/// Reactive stream of non-archived notes linked to [eventId] (`notes.linked_event_id`).

final class LinkedNotesForEventProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LinkedEventNote>>,
          List<LinkedEventNote>,
          Stream<List<LinkedEventNote>>
        >
    with
        $FutureModifier<List<LinkedEventNote>>,
        $StreamProvider<List<LinkedEventNote>> {
  /// Reactive stream of non-archived notes linked to [eventId] (`notes.linked_event_id`).
  LinkedNotesForEventProvider._({
    required LinkedNotesForEventFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'linkedNotesForEventProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$linkedNotesForEventHash();

  @override
  String toString() {
    return r'linkedNotesForEventProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<LinkedEventNote>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LinkedEventNote>> create(Ref ref) {
    final argument = this.argument as String;
    return linkedNotesForEvent(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LinkedNotesForEventProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$linkedNotesForEventHash() =>
    r'459406c54d1ce10a1d6b18809c8f3f94c2a783c5';

/// Reactive stream of non-archived notes linked to [eventId] (`notes.linked_event_id`).

final class LinkedNotesForEventFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<LinkedEventNote>>, String> {
  LinkedNotesForEventFamily._()
    : super(
        retry: null,
        name: r'linkedNotesForEventProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reactive stream of non-archived notes linked to [eventId] (`notes.linked_event_id`).

  LinkedNotesForEventProvider call(String eventId) =>
      LinkedNotesForEventProvider._(argument: eventId, from: this);

  @override
  String toString() => r'linkedNotesForEventProvider';
}

/// Action controller encapsulating Duplicate, Ignore/Unignore, and Delete mutations
/// triggered from `EventDetailScreen`.

@ProviderFor(EventDetailActions)
final eventDetailActionsProvider = EventDetailActionsProvider._();

/// Action controller encapsulating Duplicate, Ignore/Unignore, and Delete mutations
/// triggered from `EventDetailScreen`.
final class EventDetailActionsProvider
    extends $NotifierProvider<EventDetailActions, void> {
  /// Action controller encapsulating Duplicate, Ignore/Unignore, and Delete mutations
  /// triggered from `EventDetailScreen`.
  EventDetailActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventDetailActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventDetailActionsHash();

  @$internal
  @override
  EventDetailActions create() => EventDetailActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$eventDetailActionsHash() =>
    r'a681b161eaf5e395e07d74a43d40d4236b9ab345';

/// Action controller encapsulating Duplicate, Ignore/Unignore, and Delete mutations
/// triggered from `EventDetailScreen`.

abstract class _$EventDetailActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
