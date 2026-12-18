// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the platform [PermissionGateway] (overridable in unit, widget, and E2E tests).

@ProviderFor(permissionGateway)
final permissionGatewayProvider = PermissionGatewayProvider._();

/// Provides the platform [PermissionGateway] (overridable in unit, widget, and E2E tests).

final class PermissionGatewayProvider
    extends
        $FunctionalProvider<
          PermissionGateway,
          PermissionGateway,
          PermissionGateway
        >
    with $Provider<PermissionGateway> {
  /// Provides the platform [PermissionGateway] (overridable in unit, widget, and E2E tests).
  PermissionGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionGatewayHash();

  @$internal
  @override
  $ProviderElement<PermissionGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PermissionGateway create(Ref ref) {
    return permissionGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionGateway>(value),
    );
  }
}

String _$permissionGatewayHash() => r'8ae68cad0b9e42eab18c9b4f7fe0d288777ca2bd';

/// Provides the central just-in-time [PermissionService].

@ProviderFor(permissionService)
final permissionServiceProvider = PermissionServiceProvider._();

/// Provides the central just-in-time [PermissionService].

final class PermissionServiceProvider
    extends
        $FunctionalProvider<
          PermissionService,
          PermissionService,
          PermissionService
        >
    with $Provider<PermissionService> {
  /// Provides the central just-in-time [PermissionService].
  PermissionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'permissionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$permissionServiceHash();

  @$internal
  @override
  $ProviderElement<PermissionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PermissionService create(Ref ref) {
    return permissionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionService>(value),
    );
  }
}

String _$permissionServiceHash() => r'a7d415ad230af17dbd4902dfd92bf331c26117b5';
