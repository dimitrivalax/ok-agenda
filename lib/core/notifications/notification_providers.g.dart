// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Platform notification adapter provider (overridable with fakes in tests).

@ProviderFor(notificationPlatformAdapter)
final notificationPlatformAdapterProvider =
    NotificationPlatformAdapterProvider._();

/// Platform notification adapter provider (overridable with fakes in tests).

final class NotificationPlatformAdapterProvider
    extends
        $FunctionalProvider<
          NotificationPlatformAdapter,
          NotificationPlatformAdapter,
          NotificationPlatformAdapter
        >
    with $Provider<NotificationPlatformAdapter> {
  /// Platform notification adapter provider (overridable with fakes in tests).
  NotificationPlatformAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPlatformAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPlatformAdapterHash();

  @$internal
  @override
  $ProviderElement<NotificationPlatformAdapter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationPlatformAdapter create(Ref ref) {
    return notificationPlatformAdapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPlatformAdapter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPlatformAdapter>(value),
    );
  }
}

String _$notificationPlatformAdapterHash() =>
    r'e8589c00784460b4f17656ee804b1e2eda63a891';

/// Singleton [LocalNotificationService] provider.

@ProviderFor(localNotificationService)
final localNotificationServiceProvider = LocalNotificationServiceProvider._();

/// Singleton [LocalNotificationService] provider.

final class LocalNotificationServiceProvider
    extends
        $FunctionalProvider<
          LocalNotificationService,
          LocalNotificationService,
          LocalNotificationService
        >
    with $Provider<LocalNotificationService> {
  /// Singleton [LocalNotificationService] provider.
  LocalNotificationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localNotificationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localNotificationServiceHash();

  @$internal
  @override
  $ProviderElement<LocalNotificationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocalNotificationService create(Ref ref) {
    return localNotificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalNotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalNotificationService>(value),
    );
  }
}

String _$localNotificationServiceHash() =>
    r'08af2216ed4fa0e0ef9b0fdc4d9d6a0c6637f078';
