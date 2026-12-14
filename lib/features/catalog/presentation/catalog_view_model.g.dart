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
    r'ac9ae9bacb5dac4890f949de361854525aaf7375';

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

/// Весь каталог. Источник — локальная база, поэтому список обновляется сам
/// и при синхронизации, и при правке товара офлайн.

@ProviderFor(catalogAll)
final catalogAllProvider = CatalogAllProvider._();

/// Весь каталог. Источник — локальная база, поэтому список обновляется сам
/// и при синхронизации, и при правке товара офлайн.

final class CatalogAllProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CatalogProduct>>,
          List<CatalogProduct>,
          Stream<List<CatalogProduct>>
        >
    with
        $FutureModifier<List<CatalogProduct>>,
        $StreamProvider<List<CatalogProduct>> {
  /// Весь каталог. Источник — локальная база, поэтому список обновляется сам
  /// и при синхронизации, и при правке товара офлайн.
  CatalogAllProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogAllProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogAllHash();

  @$internal
  @override
  $StreamProviderElement<List<CatalogProduct>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CatalogProduct>> create(Ref ref) {
    return catalogAll(ref);
  }
}

String _$catalogAllHash() => r'ea64279782c7d284b417c87be7d5a73d81b01fa0';

/// Товары под текущим фильтром. Фильтруем в памяти: на 10 000 товаров это
/// миллисекунды, а запрос к базе на каждую букву — треть секунды.

@ProviderFor(catalogProducts)
final catalogProductsProvider = CatalogProductsProvider._();

/// Товары под текущим фильтром. Фильтруем в памяти: на 10 000 товаров это
/// миллисекунды, а запрос к базе на каждую букву — треть секунды.

final class CatalogProductsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CatalogProduct>>,
          AsyncValue<List<CatalogProduct>>,
          AsyncValue<List<CatalogProduct>>
        >
    with $Provider<AsyncValue<List<CatalogProduct>>> {
  /// Товары под текущим фильтром. Фильтруем в памяти: на 10 000 товаров это
  /// миллисекунды, а запрос к базе на каждую букву — треть секунды.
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
  $ProviderElement<AsyncValue<List<CatalogProduct>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<CatalogProduct>> create(Ref ref) {
    return catalogProducts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<CatalogProduct>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<CatalogProduct>>>(
        value,
      ),
    );
  }
}

String _$catalogProductsHash() => r'09b89ffbec63e157171ad18448056c622c24af3c';

/// Где лежит открытый товар.

@ProviderFor(productStock)
final productStockProvider = ProductStockFamily._();

/// Где лежит открытый товар.

final class ProductStockProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProductStock>,
          ProductStock,
          Stream<ProductStock>
        >
    with $FutureModifier<ProductStock>, $StreamProvider<ProductStock> {
  /// Где лежит открытый товар.
  ProductStockProvider._({
    required ProductStockFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'productStockProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productStockHash();

  @override
  String toString() {
    return r'productStockProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ProductStock> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ProductStock> create(Ref ref) {
    final argument = this.argument as String;
    return productStock(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductStockProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productStockHash() => r'af3ce19a2b2e7a755f7c376dbd87e5a0ccb89e54';

/// Где лежит открытый товар.

final class ProductStockFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ProductStock>, String> {
  ProductStockFamily._()
    : super(
        retry: null,
        name: r'productStockProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Где лежит открытый товар.

  ProductStockProvider call(String id) =>
      ProductStockProvider._(argument: id, from: this);

  @override
  String toString() => r'productStockProvider';
}

/// Темп продаж и остатки по точкам.

@ProviderFor(stockPace)
final stockPaceProvider = StockPaceProvider._();

/// Темп продаж и остатки по точкам.

final class StockPaceProvider
    extends
        $FunctionalProvider<AsyncValue<StockPace>, StockPace, Stream<StockPace>>
    with $FutureModifier<StockPace>, $StreamProvider<StockPace> {
  /// Темп продаж и остатки по точкам.
  StockPaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stockPaceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stockPaceHash();

  @$internal
  @override
  $StreamProviderElement<StockPace> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<StockPace> create(Ref ref) {
    return stockPace(ref);
  }
}

String _$stockPaceHash() => r'fa13defccc2a5f3afd1c8981552de36764dc9968';

/// Что делать с запасом товара. Ищем по названию: отчёт о продажах сводит
/// строки чеков, и id товара в нём нет. `null` — товара в каталоге нет или
/// его берут слишком редко для прогноза.

@ProviderFor(stockAdvice)
final stockAdviceProvider = StockAdviceFamily._();

/// Что делать с запасом товара. Ищем по названию: отчёт о продажах сводит
/// строки чеков, и id товара в нём нет. `null` — товара в каталоге нет или
/// его берут слишком редко для прогноза.

final class StockAdviceProvider
    extends $FunctionalProvider<StockAdvice?, StockAdvice?, StockAdvice?>
    with $Provider<StockAdvice?> {
  /// Что делать с запасом товара. Ищем по названию: отчёт о продажах сводит
  /// строки чеков, и id товара в нём нет. `null` — товара в каталоге нет или
  /// его берут слишком редко для прогноза.
  StockAdviceProvider._({
    required StockAdviceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stockAdviceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stockAdviceHash();

  @override
  String toString() {
    return r'stockAdviceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<StockAdvice?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StockAdvice? create(Ref ref) {
    final argument = this.argument as String;
    return stockAdvice(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StockAdvice? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StockAdvice?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StockAdviceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stockAdviceHash() => r'6c0198fca079990605ba58ef59b132f87c36a6c6';

/// Что делать с запасом товара. Ищем по названию: отчёт о продажах сводит
/// строки чеков, и id товара в нём нет. `null` — товара в каталоге нет или
/// его берут слишком редко для прогноза.

final class StockAdviceFamily extends $Family
    with $FunctionalFamilyOverride<StockAdvice?, String> {
  StockAdviceFamily._()
    : super(
        retry: null,
        name: r'stockAdviceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Что делать с запасом товара. Ищем по названию: отчёт о продажах сводит
  /// строки чеков, и id товара в нём нет. `null` — товара в каталоге нет или
  /// его берут слишком редко для прогноза.

  StockAdviceProvider call(String productName) =>
      StockAdviceProvider._(argument: productName, from: this);

  @override
  String toString() => r'stockAdviceProvider';
}

/// Сколько товаров под каждым фильтром в выбранной категории: число на чипе
/// совпадает с тем, что откроется по касанию.

@ProviderFor(stockFilterCounts)
final stockFilterCountsProvider = StockFilterCountsProvider._();

/// Сколько товаров под каждым фильтром в выбранной категории: число на чипе
/// совпадает с тем, что откроется по касанию.

final class StockFilterCountsProvider
    extends
        $FunctionalProvider<
          Map<StockFilter, int>,
          Map<StockFilter, int>,
          Map<StockFilter, int>
        >
    with $Provider<Map<StockFilter, int>> {
  /// Сколько товаров под каждым фильтром в выбранной категории: число на чипе
  /// совпадает с тем, что откроется по касанию.
  StockFilterCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stockFilterCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stockFilterCountsHash();

  @$internal
  @override
  $ProviderElement<Map<StockFilter, int>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<StockFilter, int> create(Ref ref) {
    return stockFilterCounts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<StockFilter, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<StockFilter, int>>(value),
    );
  }
}

String _$stockFilterCountsHash() => r'd7d97c4adc981837145d8fdafda94b88fe55eadf';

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
