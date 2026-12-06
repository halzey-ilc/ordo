// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(catalogRepository)
final catalogRepositoryProvider = CatalogRepositoryProvider._();

final class CatalogRepositoryProvider
    extends
        $FunctionalProvider<
          CatalogRepository,
          CatalogRepository,
          CatalogRepository
        >
    with $Provider<CatalogRepository> {
  CatalogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogRepositoryHash();

  @$internal
  @override
  $ProviderElement<CatalogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CatalogRepository create(Ref ref) {
    return catalogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogRepository>(value),
    );
  }
}

String _$catalogRepositoryHash() => r'04099bdfdf604209350207adfdcaaae10ca4f834';

@ProviderFor(barcodeLookup)
final barcodeLookupProvider = BarcodeLookupProvider._();

final class BarcodeLookupProvider
    extends $FunctionalProvider<BarcodeLookup, BarcodeLookup, BarcodeLookup>
    with $Provider<BarcodeLookup> {
  BarcodeLookupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'barcodeLookupProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$barcodeLookupHash();

  @$internal
  @override
  $ProviderElement<BarcodeLookup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BarcodeLookup create(Ref ref) {
    return barcodeLookup(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BarcodeLookup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BarcodeLookup>(value),
    );
  }
}

String _$barcodeLookupHash() => r'3c89f4c16169e29e91b0de4a3d8111d0f59c170e';
