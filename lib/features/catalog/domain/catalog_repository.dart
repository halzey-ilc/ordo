import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/domain/product.dart';

/// Каталог организации. Читает и пишет только локальную базу: работает
/// без сети, на сервер изменения уходят через синхронизацию.
abstract interface class CatalogRepository {
  /// Активные товары по алфавиту; новый список при каждом изменении.
  Stream<List<CatalogProduct>> watchProducts();

  /// Сохраняет товар с одним вариантом. Возвращает `id` товара, созданный
  /// на устройстве.
  Future<Result<String, CatalogFailure>> addProduct(NewProduct product);
}
