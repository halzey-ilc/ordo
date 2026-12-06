// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(stockRepository)
final stockRepositoryProvider = StockRepositoryProvider._();

final class StockRepositoryProvider
    extends
        $FunctionalProvider<StockRepository, StockRepository, StockRepository>
    with $Provider<StockRepository> {
  StockRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stockRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stockRepositoryHash();

  @$internal
  @override
  $ProviderElement<StockRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StockRepository create(Ref ref) {
    return stockRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StockRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StockRepository>(value),
    );
  }
}

String _$stockRepositoryHash() => r'5ee311356d50d29b31a1c047eaedfe21010e44c5';

@ProviderFor(stockOpsRepository)
final stockOpsRepositoryProvider = StockOpsRepositoryProvider._();

final class StockOpsRepositoryProvider
    extends
        $FunctionalProvider<
          StockOpsRepository,
          StockOpsRepository,
          StockOpsRepository
        >
    with $Provider<StockOpsRepository> {
  StockOpsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stockOpsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stockOpsRepositoryHash();

  @$internal
  @override
  $ProviderElement<StockOpsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StockOpsRepository create(Ref ref) {
    return stockOpsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StockOpsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StockOpsRepository>(value),
    );
  }
}

String _$stockOpsRepositoryHash() =>
    r'3f88f439f112e2e90288d6ba87a198996b10c1c1';
