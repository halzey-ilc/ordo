import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/domain/product.dart';

/// Каталог организации. Читает и пишет только локальную базу: работает
/// без сети, на сервер изменения уходят через синхронизацию.
abstract interface class CatalogRepository {
  /// Активные товары по алфавиту; новый список при каждом изменении.
  ///
  /// [query] ищет по названию, бренду, варианту, артикулу и штрихкоду.
  Stream<List<CatalogProduct>> watchProducts({
    String? categoryId,
    String query = '',
  });

  Stream<List<Category>> watchCategories();

  /// Кастомные поля вариантов, кроме тех, что уже есть колонками.
  Stream<List<CustomField>> watchVariantFields();

  /// `null` — товара нет или он в архиве.
  Stream<ProductDetails?> watchProduct(String id);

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

  /// Фото товара: путь в хранилище или `null` — убрать фото.
  Future<Result<void, CatalogFailure>> setPhoto(
    String productId,
    String? photoPath,
  );

  Future<Result<Category, CatalogFailure>> addCategory(String name);
}
