// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(timezoneService)
final timezoneServiceProvider = TimezoneServiceProvider._();

final class TimezoneServiceProvider
    extends
        $FunctionalProvider<TimezoneService, TimezoneService, TimezoneService>
    with $Provider<TimezoneService> {
  TimezoneServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timezoneServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timezoneServiceHash();

  @$internal
  @override
  $ProviderElement<TimezoneService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TimezoneService create(Ref ref) {
    return timezoneService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimezoneService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimezoneService>(value),
    );
  }
}

String _$timezoneServiceHash() => r'4a03c25598977176c310f085b003a9b486d50339';

@ProviderFor(deviceTimezoneProvider)
final deviceTimezoneProviderProvider = DeviceTimezoneProviderProvider._();

final class DeviceTimezoneProviderProvider
    extends
        $FunctionalProvider<
          DeviceTimezoneProvider,
          DeviceTimezoneProvider,
          DeviceTimezoneProvider
        >
    with $Provider<DeviceTimezoneProvider> {
  DeviceTimezoneProviderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceTimezoneProviderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceTimezoneProviderHash();

  @$internal
  @override
  $ProviderElement<DeviceTimezoneProvider> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceTimezoneProvider create(Ref ref) {
    return deviceTimezoneProvider(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceTimezoneProvider value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceTimezoneProvider>(value),
    );
  }
}

String _$deviceTimezoneProviderHash() =>
    r'9bba94ef1e003d0b62c5703d4eb254a07afcb3ea';

@ProviderFor(rruleEngine)
final rruleEngineProvider = RruleEngineProvider._();

final class RruleEngineProvider
    extends $FunctionalProvider<RruleEngine, RruleEngine, RruleEngine>
    with $Provider<RruleEngine> {
  RruleEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rruleEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rruleEngineHash();

  @$internal
  @override
  $ProviderElement<RruleEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RruleEngine create(Ref ref) {
    return rruleEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RruleEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RruleEngine>(value),
    );
  }
}

String _$rruleEngineHash() => r'ef20d310fddabf7f16295ed9965fd61e4d3b846b';

@ProviderFor(holidayService)
final holidayServiceProvider = HolidayServiceProvider._();

final class HolidayServiceProvider
    extends $FunctionalProvider<HolidayService, HolidayService, HolidayService>
    with $Provider<HolidayService> {
  HolidayServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'holidayServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$holidayServiceHash();

  @$internal
  @override
  $ProviderElement<HolidayService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HolidayService create(Ref ref) {
    return holidayService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HolidayService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HolidayService>(value),
    );
  }
}

String _$holidayServiceHash() => r'ea231757539fb4e8f7233dc91f8a0d15463d0d38';

@ProviderFor(nativeCalendarGateway)
final nativeCalendarGatewayProvider = NativeCalendarGatewayProvider._();

final class NativeCalendarGatewayProvider
    extends
        $FunctionalProvider<
          NativeCalendarGateway,
          NativeCalendarGateway,
          NativeCalendarGateway
        >
    with $Provider<NativeCalendarGateway> {
  NativeCalendarGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nativeCalendarGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nativeCalendarGatewayHash();

  @$internal
  @override
  $ProviderElement<NativeCalendarGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NativeCalendarGateway create(Ref ref) {
    return nativeCalendarGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NativeCalendarGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NativeCalendarGateway>(value),
    );
  }
}

String _$nativeCalendarGatewayHash() =>
    r'dc8bce2cdc994e947037b69974a7a38b07fa5c24';

@ProviderFor(contactsGateway)
final contactsGatewayProvider = ContactsGatewayProvider._();

final class ContactsGatewayProvider
    extends
        $FunctionalProvider<ContactsGateway, ContactsGateway, ContactsGateway>
    with $Provider<ContactsGateway> {
  ContactsGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contactsGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contactsGatewayHash();

  @$internal
  @override
  $ProviderElement<ContactsGateway> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ContactsGateway create(Ref ref) {
    return contactsGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContactsGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContactsGateway>(value),
    );
  }
}

String _$contactsGatewayHash() => r'839532a322dac8b87f133891df16d9bd9c1cda81';

@ProviderFor(calendarRepository)
final calendarRepositoryProvider = CalendarRepositoryProvider._();

final class CalendarRepositoryProvider
    extends
        $FunctionalProvider<
          CalendarRepository,
          CalendarRepository,
          CalendarRepository
        >
    with $Provider<CalendarRepository> {
  CalendarRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarRepositoryHash();

  @$internal
  @override
  $ProviderElement<CalendarRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CalendarRepository create(Ref ref) {
    return calendarRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarRepository>(value),
    );
  }
}

String _$calendarRepositoryHash() =>
    r'621a1511f0ef5ee7c941fcd5024e58ddaa821a3c';
