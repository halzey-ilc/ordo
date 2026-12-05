// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Текущий фильтр каталога: категория и строка поиска.

@ProviderFor(CatalogFilterState)
final catalogFilterStateProvider = CatalogFilterStateProvider._();

/// Текущий фильтр каталога: категория и строка поиска.
final class CatalogFilterStateProvider
    extends $NotifierProvider<CatalogFilterState, CatalogFilter> {
  /// Текущий фильтр каталога: категория и строка поиска.
  CatalogFilterStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogFilterStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogFilterStateHash();

  @$internal
  @override
  CatalogFilterState create() => CatalogFilterState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogFilter>(value),
    );
  }
}

String _$catalogFilterStateHash() =>
    r'b2b164c71a422812faca83576ac8044488a4410d';

/// Текущий фильтр каталога: категория и строка поиска.

abstract class _$CatalogFilterState extends $Notifier<CatalogFilter> {
  CatalogFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CatalogFilter, CatalogFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CatalogFilter, CatalogFilter>,
              CatalogFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Список товаров. Источник — локальная база, поэтому список обновляется
/// сам и при синхронизации, и при правке товара офлайн.

@ProviderFor(catalogProducts)
final catalogProductsProvider = CatalogProductsProvider._();

/// Список товаров. Источник — локальная база, поэтому список обновляется
/// сам и при синхронизации, и при правке товара офлайн.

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
  /// сам и при синхронизации, и при правке товара офлайн.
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

String _$catalogProductsHash() => r'554af6ff8d55046bbbfb49903edf637554201189';

@ProviderFor(catalogCategories)
final catalogCategoriesProvider = CatalogCategoriesProvider._();

final class CatalogCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Category>>,
          List<Category>,
          Stream<List<Category>>
        >
    with $FutureModifier<List<Category>>, $StreamProvider<List<Category>> {
  CatalogCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogCategoriesHash();

  @$internal
  @override
  $StreamProviderElement<List<Category>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Category>> create(Ref ref) {
    return catalogCategories(ref);
  }
}

String _$catalogCategoriesHash() => r'6c687a521863e5cd7a7fb03aaa7feda8b00b8afc';

@ProviderFor(variantFields)
final variantFieldsProvider = VariantFieldsProvider._();

final class VariantFieldsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CustomField>>,
          List<CustomField>,
          Stream<List<CustomField>>
        >
    with
        $FutureModifier<List<CustomField>>,
        $StreamProvider<List<CustomField>> {
  VariantFieldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'variantFieldsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$variantFieldsHash();

  @$internal
  @override
  $StreamProviderElement<List<CustomField>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CustomField>> create(Ref ref) {
    return variantFields(ref);
  }
}

String _$variantFieldsHash() => r'6a5de5de965de5355dec90aa8b05c8494817c03b';

@ProviderFor(canEditCatalog)
final canEditCatalogProvider = CanEditCatalogProvider._();

final class CanEditCatalogProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  CanEditCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canEditCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canEditCatalogHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return canEditCatalog(ref);
  }
}

String _$canEditCatalogHash() => r'324684ff1eec2ccbcf6b01ba8e98877cb3446af8';

@ProviderFor(productDetails)
final productDetailsProvider = ProductDetailsFamily._();

final class ProductDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProductDetails?>,
          ProductDetails?,
          Stream<ProductDetails?>
        >
    with $FutureModifier<ProductDetails?>, $StreamProvider<ProductDetails?> {
  ProductDetailsProvider._({
    required ProductDetailsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'productDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productDetailsHash();

  @override
  String toString() {
    return r'productDetailsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ProductDetails?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ProductDetails?> create(Ref ref) {
    final argument = this.argument as String;
    return productDetails(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productDetailsHash() => r'31f92bead29f9f3d90aa0e6fba252514bf8a9acc';

final class ProductDetailsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ProductDetails?>, String> {
  ProductDetailsFamily._()
    : super(
        retry: null,
        name: r'productDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProductDetailsProvider call(String id) =>
      ProductDetailsProvider._(argument: id, from: this);

  @override
  String toString() => r'productDetailsProvider';
}

/// Сохранение товара из редактора.

@ProviderFor(ProductEditorViewModel)
final productEditorViewModelProvider = ProductEditorViewModelProvider._();

/// Сохранение товара из редактора.
final class ProductEditorViewModelProvider
    extends $NotifierProvider<ProductEditorViewModel, ProductEditorState> {
  /// Сохранение товара из редактора.
  ProductEditorViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productEditorViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productEditorViewModelHash();

  @$internal
  @override
  ProductEditorViewModel create() => ProductEditorViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProductEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProductEditorState>(value),
    );
  }
}

String _$productEditorViewModelHash() =>
    r'7009c69ab10032015d492c2ac0fade6b33f3f8ee';

/// Сохранение товара из редактора.

abstract class _$ProductEditorViewModel extends $Notifier<ProductEditorState> {
  ProductEditorState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProductEditorState, ProductEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProductEditorState, ProductEditorState>,
              ProductEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Действия в карточке товара.

@ProviderFor(CatalogActions)
final catalogActionsProvider = CatalogActionsProvider._();

/// Действия в карточке товара.
final class CatalogActionsProvider
    extends $NotifierProvider<CatalogActions, void> {
  /// Действия в карточке товара.
  CatalogActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogActionsHash();

  @$internal
  @override
  CatalogActions create() => CatalogActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$catalogActionsHash() => r'89cde469cbc560aea608886787dff4d3cdf94dd1';

/// Действия в карточке товара.

abstract class _$CatalogActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
