// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Список товаров. Источник — локальная база, поэтому список обновляется
/// сам и при синхронизации, и при добавлении товара офлайн.

@ProviderFor(catalogProducts)
final catalogProductsProvider = CatalogProductsProvider._();

/// Список товаров. Источник — локальная база, поэтому список обновляется
/// сам и при синхронизации, и при добавлении товара офлайн.

final class CatalogProductsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CatalogProduct>>,
          List<CatalogProduct>,
          Stream<List<CatalogProduct>>
        >
    with
        $FutureModifier<List<CatalogProduct>>,
        $StreamProvider<List<CatalogProduct>> {
  /// Список товаров. Источник — локальная база, поэтому список обновляется
  /// сам и при синхронизации, и при добавлении товара офлайн.
  CatalogProductsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogProductsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogProductsHash();

  @$internal
  @override
  $StreamProviderElement<List<CatalogProduct>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CatalogProduct>> create(Ref ref) {
    return catalogProducts(ref);
  }
}

String _$catalogProductsHash() => r'f41df8682fc75ae0e06727054a06027be3ec5ba2';

/// Форма нового товара: проверка ввода и сохранение.

@ProviderFor(AddProductViewModel)
final addProductViewModelProvider = AddProductViewModelProvider._();

/// Форма нового товара: проверка ввода и сохранение.
final class AddProductViewModelProvider
    extends $NotifierProvider<AddProductViewModel, AddProductState> {
  /// Форма нового товара: проверка ввода и сохранение.
  AddProductViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addProductViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addProductViewModelHash();

  @$internal
  @override
  AddProductViewModel create() => AddProductViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddProductState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddProductState>(value),
    );
  }
}

String _$addProductViewModelHash() =>
    r'1c94882195e92c50ad128ce501ab1c2f9ebe446a';

/// Форма нового товара: проверка ввода и сохранение.

abstract class _$AddProductViewModel extends $Notifier<AddProductState> {
  AddProductState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AddProductState, AddProductState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AddProductState, AddProductState>,
              AddProductState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
