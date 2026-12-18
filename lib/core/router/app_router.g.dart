// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Declarative GoRouter configuration with a 4-tab [StatefulShellRoute.indexedStack]
/// (`01-ARCHITECTURE-TECHNIQUE.md` section 4).

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Declarative GoRouter configuration with a 4-tab [StatefulShellRoute.indexedStack]
/// (`01-ARCHITECTURE-TECHNIQUE.md` section 4).

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Declarative GoRouter configuration with a 4-tab [StatefulShellRoute.indexedStack]
  /// (`01-ARCHITECTURE-TECHNIQUE.md` section 4).
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'e4a7d17d2d36f0fa09132fedd7d1de97bce99f89';
