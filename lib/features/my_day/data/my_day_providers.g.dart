// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_day_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the Open-Meteo HTTP client (overridable in tests).

@ProviderFor(openMeteoService)
final openMeteoServiceProvider = OpenMeteoServiceProvider._();

/// Provides the Open-Meteo HTTP client (overridable in tests).

final class OpenMeteoServiceProvider
    extends
        $FunctionalProvider<
          OpenMeteoService,
          OpenMeteoService,
          OpenMeteoService
        >
    with $Provider<OpenMeteoService> {
  /// Provides the Open-Meteo HTTP client (overridable in tests).
  OpenMeteoServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openMeteoServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openMeteoServiceHash();

  @$internal
  @override
  $ProviderElement<OpenMeteoService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OpenMeteoService create(Ref ref) {
    return openMeteoService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpenMeteoService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpenMeteoService>(value),
    );
  }
}

String _$openMeteoServiceHash() => r'7d9a3b0aca34a24d9b866e8c72e3538059e253b4';

/// Provides the platform GPS [LocationGateway] (overridable in tests & E2E).

@ProviderFor(locationGateway)
final locationGatewayProvider = LocationGatewayProvider._();

/// Provides the platform GPS [LocationGateway] (overridable in tests & E2E).

final class LocationGatewayProvider
    extends
        $FunctionalProvider<LocationGateway, LocationGateway, LocationGateway>
    with $Provider<LocationGateway> {
  /// Provides the platform GPS [LocationGateway] (overridable in tests & E2E).
  LocationGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationGatewayHash();

  @$internal
  @override
  $ProviderElement<LocationGateway> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocationGateway create(Ref ref) {
    return locationGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationGateway>(value),
    );
  }
}

String _$locationGatewayHash() => r'9b5edd82dc7fb05058a949c68269636d8bbc392a';

/// Provides the Drift-cached [WeatherRepository].

@ProviderFor(weatherRepository)
final weatherRepositoryProvider = WeatherRepositoryProvider._();

/// Provides the Drift-cached [WeatherRepository].

final class WeatherRepositoryProvider
    extends
        $FunctionalProvider<
          WeatherRepository,
          WeatherRepository,
          WeatherRepository
        >
    with $Provider<WeatherRepository> {
  /// Provides the Drift-cached [WeatherRepository].
  WeatherRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherRepositoryHash();

  @$internal
  @override
  $ProviderElement<WeatherRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WeatherRepository create(Ref ref) {
    return weatherRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeatherRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeatherRepository>(value),
    );
  }
}

String _$weatherRepositoryHash() => r'c715b250387b78216c60e8367e633cbfa8f1974b';

/// Provides the [MyDayAgendaUseCase] combining calendar items and overdue tasks.

@ProviderFor(myDayAgendaUseCase)
final myDayAgendaUseCaseProvider = MyDayAgendaUseCaseProvider._();

/// Provides the [MyDayAgendaUseCase] combining calendar items and overdue tasks.

final class MyDayAgendaUseCaseProvider
    extends
        $FunctionalProvider<
          MyDayAgendaUseCase,
          MyDayAgendaUseCase,
          MyDayAgendaUseCase
        >
    with $Provider<MyDayAgendaUseCase> {
  /// Provides the [MyDayAgendaUseCase] combining calendar items and overdue tasks.
  MyDayAgendaUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myDayAgendaUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myDayAgendaUseCaseHash();

  @$internal
  @override
  $ProviderElement<MyDayAgendaUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MyDayAgendaUseCase create(Ref ref) {
    return myDayAgendaUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MyDayAgendaUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MyDayAgendaUseCase>(value),
    );
  }
}

String _$myDayAgendaUseCaseHash() =>
    r'48e4e4ca267701be2dbdca694ebbaf17b4a41a7c';
