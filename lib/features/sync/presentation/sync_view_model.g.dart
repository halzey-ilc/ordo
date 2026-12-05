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
