// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the private local media storage adapter (`core/storage/`).

@ProviderFor(localMediaStorage)
final localMediaStorageProvider = LocalMediaStorageProvider._();

/// Provides the private local media storage adapter (`core/storage/`).

final class LocalMediaStorageProvider
    extends
        $FunctionalProvider<
          LocalMediaStorage,
          LocalMediaStorage,
          LocalMediaStorage
        >
    with $Provider<LocalMediaStorage> {
  /// Provides the private local media storage adapter (`core/storage/`).
  LocalMediaStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localMediaStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localMediaStorageHash();

  @$internal
  @override
  $ProviderElement<LocalMediaStorage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocalMediaStorage create(Ref ref) {
    return localMediaStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalMediaStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalMediaStorage>(value),
    );
  }
}

String _$localMediaStorageHash() => r'58cca8ac72ffcd9c7c620413e909e6776a53f172';

/// Provides the isolated image picker gateway (`image_picker`).

@ProviderFor(imagePickerGateway)
final imagePickerGatewayProvider = ImagePickerGatewayProvider._();

/// Provides the isolated image picker gateway (`image_picker`).

final class ImagePickerGatewayProvider
    extends
        $FunctionalProvider<
          ImagePickerGateway,
          ImagePickerGateway,
          ImagePickerGateway
        >
    with $Provider<ImagePickerGateway> {
  /// Provides the isolated image picker gateway (`image_picker`).
  ImagePickerGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'imagePickerGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$imagePickerGatewayHash();

  @$internal
  @override
  $ProviderElement<ImagePickerGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ImagePickerGateway create(Ref ref) {
    return imagePickerGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImagePickerGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImagePickerGateway>(value),
    );
  }
}

String _$imagePickerGatewayHash() =>
    r'b70abec3fd64c92fcb94a20fc89143c585869307';
