// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fine_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fineRepository)
final fineRepositoryProvider = FineRepositoryProvider._();

final class FineRepositoryProvider
    extends $FunctionalProvider<FineRepository, FineRepository, FineRepository>
    with $Provider<FineRepository> {
  FineRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fineRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fineRepositoryHash();

  @$internal
  @override
  $ProviderElement<FineRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FineRepository create(Ref ref) {
    return fineRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FineRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FineRepository>(value),
    );
  }
}

String _$fineRepositoryHash() => r'0bad9e556ff794b9b0f9eadbb8b31640678ad3a2';
