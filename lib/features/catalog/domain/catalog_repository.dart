import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/domain/price_edit.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/product_stock.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';

/// Каталог организации. Читает и пишет только локальную базу: работает
/// без сети, на сервер изменения уходят через синхронизацию.
abstract interface class CatalogRepository {
  /// Активные товары по алфавиту; новый список при каждом изменении.
  Stream<List<CatalogProduct>> watchProducts();

  /// Темп продаж и остатки по точкам для экрана «Склад».
  Stream<StockPace> watchStockPace();

  Stream<List<Category>> watchCategories();

  /// Кастомные поля вариантов, кроме тех, что уже есть колонками.
  Stream<List<CustomField>> watchVariantFields();

  /// `null` — товара нет или он в архиве.
  Stream<ProductDetails?> watchProduct(String id);

  /// Остатки товара по точкам и его телефоны в продаже.
  Stream<ProductStock> watchProductStock(String id);

  /// Может ли текущий пользователь менять каталог.
  Stream<bool> watchCanEdit();

  /// Создаёт товар ([productId] `null`) или сохраняет изменения.
  /// Варианты, которых нет в черновике, уходят в архив: продажи по ним
  /// остаются в истории. Возвращает `id` товара.
  Future<Result<String, CatalogFailure>> saveProduct(
    ProductDraft draft, {
    String? productId,
  });

  Future<Result<void, CatalogFailure>> archiveProduct(String productId);

  /// Меняет только цены продажи, одной транзакцией. Минимальная цена выше
  /// новой опускается до неё: иначе сервер отверг бы строку.
  Future<Result<void, CatalogFailure>> setPrices(List<PriceEdit> edits);

  /// Фото товара: путь в хранилище или `null` — убрать фото.
  Future<Result<void, CatalogFailure>> setPhoto(
    String productId,
    String? photoPath,
  );

  Future<Result<Category, CatalogFailure>> addCategory(String name);
}
