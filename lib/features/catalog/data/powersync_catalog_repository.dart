import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/domain/catalog_repository.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:powersync/powersync.dart';

/// Каталог в локальной базе PowerSync.
final class PowerSyncCatalogRepository implements CatalogRepository {
  new({
    required this._db,
    required this._currentUserId,
    String Function()? newId,
    DateTime Function()? clock,
  }) : _newId = newId ?? uuid.v4,
       _clock = clock ?? DateTime.now;

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;
  final String Function() _newId;
  final DateTime Function() _clock;

  // Разные валюты у вариантов: минимальную цену не считаем (см. minPrice).
  static const _productsQuery = '''
    SELECT p.id, p.name, p.brand, p.tracking,
           count(v.id) AS variant_count,
           min(v.sale_price_minor) AS min_price_minor,
           min(v.price_currency) AS currency,
           count(DISTINCT v.price_currency) AS currency_count
    FROM products p
    LEFT JOIN product_variants v
      ON v.product_id = p.id AND v.archived_at IS NULL
    WHERE p.archived_at IS NULL
    GROUP BY p.id
    ORDER BY p.name
  ''';

  @override
  Stream<List<CatalogProduct>> watchProducts() => _db
      .watch(_productsQuery)
      .map((rows) => rows.map<CatalogProduct>(_toProduct).toList());

  @override
  Future<Result<String, CatalogFailure>> addProduct(NewProduct product) async {
    final orgId = await _currentOrgId();
    if (orgId == null) return const Err(CatalogNoOrganization());

    final productId = _newId();
    final variantId = _newId();
    // Время создания ставит устройство: товар может уйти на сервер через
    // несколько часов, а дата должна быть моментом создания.
    final now = _clock().toUtc().toIso8601String();

    // Одна транзакция: товар без варианта или вариант без товара на
    // устройстве не появятся. На сервер они уйдут той же транзакцией.
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO products '
        '(id, org_id, name, tracking, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [productId, orgId, product.name, product.tracking.code, now, now],
      );
      await tx.execute(
        'INSERT INTO product_variants (id, org_id, product_id, name, '
        'price_currency, sale_price_minor, min_price_minor, '
        'created_at, updated_at) '
        "VALUES (?, ?, ?, '', ?, ?, 0, ?, ?)",
        [
          variantId,
          orgId,
          productId,
          product.price.currency.code,
          product.price.amountMinor,
          now,
          now,
        ],
      );
    });
    return Ok(productId);
  }

  Future<String?> _currentOrgId() async {
    final userId = _currentUserId();
    if (userId == null) return null;
    // Пока одна организация на пользователя; выбор магазина — в Фазе 1.
    final row = await _db.getOptional(
      'SELECT org_id FROM memberships WHERE user_id = ? AND is_active = 1 '
      'ORDER BY created_at LIMIT 1',
      [userId],
    );
    return row?['org_id'] as String?;
  }

  static CatalogProduct _toProduct(Map<String, Object?> row) {
    final variantCount = row['variant_count']! as int;
    final minPriceMinor = row['min_price_minor'] as int?;
    final currencyCode = row['currency'] as String?;
    final currency = currencyCode == null
        ? null
        : Currency.fromCode(currencyCode);
    final singleCurrency = row['currency_count'] == 1;
    return CatalogProduct(
      id: row['id']! as String,
      name: row['name'] as String? ?? '',
      brand: row['brand'] as String?,
      tracking: ProductTracking.fromCode(row['tracking']! as String),
      variantCount: variantCount,
      minPrice: minPriceMinor != null && currency != null && singleCurrency
          ? Money(minPriceMinor, currency)
          : null,
    );
  }
}
