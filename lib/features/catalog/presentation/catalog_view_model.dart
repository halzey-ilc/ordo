import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/data/catalog_providers.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'catalog_view_model.g.dart';

/// Фильтр списка товаров.
@immutable
final class CatalogFilter {
  const new({this.categoryId, this.query = ''});

  final String? categoryId;
  final String query;

  @override
  bool operator ==(Object other) =>
      other is CatalogFilter &&
      other.categoryId == categoryId &&
      other.query == query;

  @override
  int get hashCode => Object.hash(categoryId, query);
}

/// Текущий фильтр каталога: категория и строка поиска.
@riverpod
class CatalogFilterState extends _$CatalogFilterState {
  @override
  CatalogFilter build() => const CatalogFilter();

  void setCategory(String? categoryId) =>
      state = CatalogFilter(categoryId: categoryId, query: state.query);

  void setQuery(String query) =>
      state = CatalogFilter(categoryId: state.categoryId, query: query);
}

/// Список товаров. Источник — локальная база, поэтому список обновляется
/// сам и при синхронизации, и при правке товара офлайн.
@riverpod
Stream<List<CatalogProduct>> catalogProducts(Ref ref) {
  final filter = ref.watch(catalogFilterStateProvider);
  return ref
      .watch(catalogRepositoryProvider)
      .watchProducts(categoryId: filter.categoryId, query: filter.query);
}

@riverpod
Stream<List<Category>> catalogCategories(Ref ref) =>
    ref.watch(catalogRepositoryProvider).watchCategories();

@riverpod
Stream<List<CustomField>> variantFields(Ref ref) =>
    ref.watch(catalogRepositoryProvider).watchVariantFields();

@riverpod
Stream<bool> canEditCatalog(Ref ref) =>
    ref.watch(catalogRepositoryProvider).watchCanEdit();

@riverpod
Stream<ProductDetails?> productDetails(Ref ref, String id) =>
    ref.watch(catalogRepositoryProvider).watchProduct(id);

/// Цена вводится целыми сомами, пробелы между разрядами допустимы.
/// `null` — ввод не число.
Money? parseSom(String input) {
  final digits = input.replaceAll(RegExp(r'\s'), '');
  if (!RegExp(r'^\d{1,9}$').hasMatch(digits)) return null;
  return Money.major(int.parse(digits), Currency.kgs);
}

/// Сырые поля варианта из формы.
@immutable
final class VariantInput {
  const new({
    required this.name,
    required this.salePrice,
    this.id,
    this.minPrice = '',
    this.sku = '',
    this.barcode = '',
    this.warrantyMonths = '',
    this.attributes = const {},
  });

  final String? id;
  final String name;
  final String salePrice;

  /// Пусто — минимальная цена равна розничной.
  final String minPrice;
  final String sku;
  final String barcode;
  final String warrantyMonths;
  final Map<String, Object?> attributes;
}

@immutable
final class ProductEditorState {
  const new({this.isSaving = false, this.error, this.variantIndex});

  final bool isSaving;
  final CatalogFailure? error;

  /// Номер варианта, в котором ошибка.
  final int? variantIndex;
}

/// Сохранение товара из редактора.
@riverpod
class ProductEditorViewModel extends _$ProductEditorViewModel {
  @override
  ProductEditorState build() => const ProductEditorState();

  /// `true` — товар сохранён на устройстве, редактор можно закрыть.
  Future<bool> save({
    required String? productId,
    required String name,
    required String brand,
    required String? categoryId,
    required ProductTracking tracking,
    required List<VariantInput> variants,
  }) async {
    if (state.isSaving) return false;
    final drafts = <VariantDraft>[];
    for (final (index, input) in variants.indexed) {
      final draft = _variant(input);
      switch (draft) {
        case Err(:final failure):
          state = ProductEditorState(error: failure, variantIndex: index);
          return false;
        case Ok(:final value):
          drafts.add(value);
      }
    }
    final product = ProductDraft.create(
      name: name,
      brand: brand,
      categoryId: categoryId,
      tracking: tracking,
      variants: drafts,
    );
    switch (product) {
      case Err(:final failure):
        state = ProductEditorState(error: failure);
        return false;
      case Ok(:final value):
        state = const ProductEditorState(isSaving: true);
        final result = await ref
            .read(catalogRepositoryProvider)
            .saveProduct(value, productId: productId);
        if (!ref.mounted) return result.isOk;
        state = ProductEditorState(error: result.failureOrNull);
        return result.isOk;
    }
  }

  static Result<VariantDraft, CatalogFailure> _variant(VariantInput input) {
    final sale = parseSom(input.salePrice);
    if (sale == null) return const Err(ProductPriceInvalid());
    Money? min;
    if (input.minPrice.trim().isNotEmpty) {
      min = parseSom(input.minPrice);
      if (min == null) return const Err(ProductPriceInvalid());
    }
    int? warranty;
    if (input.warrantyMonths.trim().isNotEmpty) {
      warranty = int.tryParse(input.warrantyMonths.trim());
      if (warranty == null) return const Err(WarrantyInvalid());
    }
    return VariantDraft.create(
      id: input.id,
      name: input.name,
      salePrice: sale,
      minPrice: min,
      sku: input.sku,
      barcode: input.barcode,
      warrantyMonths: warranty,
      attributes: input.attributes,
    );
  }
}

/// Действия в карточке товара.
@riverpod
class CatalogActions extends _$CatalogActions {
  @override
  void build() {}

  Future<Result<void, CatalogFailure>> archive(String productId) =>
      ref.read(catalogRepositoryProvider).archiveProduct(productId);

  Future<Result<Category, CatalogFailure>> addCategory(String name) =>
      ref.read(catalogRepositoryProvider).addCategory(name);
}
