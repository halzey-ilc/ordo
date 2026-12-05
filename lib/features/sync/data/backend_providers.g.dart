// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backend_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Клиент Supabase. Переопределяется в `main` после `Backend.open`.

@ProviderFor(supabaseClient)
final supabaseClientProvider = SupabaseClientProvider._();

/// Клиент Supabase. Переопределяется в `main` после `Backend.open`.

final class SupabaseClientProvider
    extends $FunctionalProvider<SupabaseClient, SupabaseClient, SupabaseClient>
    with $Provider<SupabaseClient> {
  /// Клиент Supabase. Переопределяется в `main` после `Backend.open`.
  SupabaseClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supabaseClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supabaseClientHash();

  @$internal
  @override
  $ProviderElement<SupabaseClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SupabaseClient create(Ref ref) {
    return supabaseClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SupabaseClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SupabaseClient>(value),
    );
  }
}

String _$supabaseClientHash() => r'593c544655f2f2ae4d1f7fd69ef85c63d7385ae3';

/// Локальная база PowerSync. Переопределяется в `main` после `Backend.open`.

@ProviderFor(powerSyncDatabase)
final powerSyncDatabaseProvider = PowerSyncDatabaseProvider._();

/// Локальная база PowerSync. Переопределяется в `main` после `Backend.open`.

final class PowerSyncDatabaseProvider
    extends
        $FunctionalProvider<
          PowerSyncDatabase,
          PowerSyncDatabase,
          PowerSyncDatabase
        >
    with $Provider<PowerSyncDatabase> {
  /// Локальная база PowerSync. Переопределяется в `main` после `Backend.open`.
  PowerSyncDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'powerSyncDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$powerSyncDatabaseHash();

  @$internal
  @override
  $ProviderElement<PowerSyncDatabase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PowerSyncDatabase create(Ref ref) {
    return powerSyncDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PowerSyncDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PowerSyncDatabase>(value),
    );
  }
}

String _$powerSyncDatabaseHash() => r'169f3952daace4e639116a35d83428b2d60bd941';

@ProviderFor(syncStateRepository)
final syncStateRepositoryProvider = SyncStateRepositoryProvider._();

final class SyncStateRepositoryProvider
    extends
        $FunctionalProvider<
          SyncStateRepository,
          SyncStateRepository,
          SyncStateRepository
        >
    with $Provider<SyncStateRepository> {
  SyncStateRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStateRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStateRepositoryHash();

  @$internal
  @override
  $ProviderElement<SyncStateRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SyncStateRepository create(Ref ref) {
    return syncStateRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStateRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncStateRepository>(value),
    );
  }
}

String _$syncStateRepositoryHash() =>
    r'46ca1ade0087f73a68e2146568692db2b2eeaf68';

@ProviderFor(signOutService)
final signOutServiceProvider = SignOutServiceProvider._();

final class SignOutServiceProvider
    extends $FunctionalProvider<SignOutService, SignOutService, SignOutService>
    with $Provider<SignOutService> {
  SignOutServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signOutServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signOutServiceHash();

  @$internal
  @override
  $ProviderElement<SignOutService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SignOutService create(Ref ref) {
    return signOutService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignOutService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignOutService>(value),
    );
  }
}

String _$signOutServiceHash() => r'3485f394eb15bfecb4700d1a73bd6d428babf87c';
