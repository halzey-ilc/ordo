// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Состояние синхронизации для индикатора на экранах.

@ProviderFor(syncState)
final syncStateProvider = SyncStateProvider._();

/// Состояние синхронизации для индикатора на экранах.

final class SyncStateProvider
    extends
        $FunctionalProvider<AsyncValue<SyncState>, SyncState, Stream<SyncState>>
    with $FutureModifier<SyncState>, $StreamProvider<SyncState> {
  /// Состояние синхронизации для индикатора на экранах.
  SyncStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStateHash();

  @$internal
  @override
  $StreamProviderElement<SyncState> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SyncState> create(Ref ref) {
    return syncState(ref);
  }
}

String _$syncStateHash() => r'469c5b0ee909d11f812a30d757305b43b161fdd2';

/// Сколько записей магазина лежит на телефоне.

@ProviderFor(databaseSize)
final databaseSizeProvider = DatabaseSizeProvider._();

/// Сколько записей магазина лежит на телефоне.

final class DatabaseSizeProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Сколько записей магазина лежит на телефоне.
  DatabaseSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseSizeHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return databaseSize(ref);
  }
}

String _$databaseSizeHash() => r'30799c4d67f536eafa8f2b46b52cfc9355ba6f03';
