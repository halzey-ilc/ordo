import 'dart:convert';

import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/domain/catalog_repository.dart';
import 'package:ordo/features/catalog/domain/price_edit.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/product_stock.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';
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

  /// Кастомные поля, которые в базе уже есть колонками варианта.
  static const _columnFields = {'warranty_months'};

  // Разные валюты у вариантов: минимальную цену не считаем (см. minPrice).
  // haystack — текст для поиска: SQLite не умеет lower() для кириллицы,
  // поэтому фильтруем в Dart.
  //
  // Варианты сводятся по товару одним проходом, потом соединяются с
  // товарами: прямое соединение с GROUP BY перебирало все варианты на
  // каждый товар и на 10 000 товаров открывалось полторы минуты.
  static const _productsQuery = '''
    SELECT p.id, p.name, p.brand, p.tracking, p.category_id, p.photo_path,
           coalesce(a.variant_count, 0) AS variant_count,
           a.min_price_minor, a.currency, a.currency_count, a.haystack,
           coalesce(s.on_hand, 0) AS on_hand,
           u.oldest_received_at, coalesce(u.trade_ins, 0) AS trade_ins
    FROM products p
    LEFT JOIN (
      SELECT product_id,
             count(*) AS variant_count,
             min(sale_price_minor) AS min_price_minor,
             min(price_currency) AS currency,
             count(DISTINCT price_currency) AS currency_count,
             group_concat(
               name || ' ' || coalesce(sku, '') || ' ' ||
               coalesce(barcode, ''), ' '
             ) AS haystack
      FROM product_variants
      WHERE archived_at IS NULL
      GROUP BY product_id
    ) a ON a.product_id = p.id
    LEFT JOIN (
      SELECT v.product_id, sum(b.qty) AS on_hand
      FROM stock_balances b
      JOIN product_variants v ON v.id = b.variant_id
      GROUP BY v.product_id
    ) s ON s.product_id = p.id
    LEFT JOIN (
      SELECT v.product_id,
             min(su.received_at) AS oldest_received_at,
             sum(su.condition = 'used') AS trade_ins
      FROM serial_units su
      JOIN product_variants v ON v.id = su.variant_id
      WHERE su.status = 'in_stock'
      GROUP BY v.product_id
    ) u ON u.product_id = p.id
    WHERE p.archived_at IS NULL
    ORDER BY p.name
  ''';

  @override
  Stream<List<CatalogProduct>> watchProducts() => _db
      .watch(_productsQuery)
      .map((rows) => [for (final row in rows) _toProduct(row)]);

  @override
  Stream<StockPace> watchStockPace() => _db
      .watch(
        'SELECT 1',
        // Сводка подождёт секунду: при синхронизации таблицы меняются пачками.
        throttle: const Duration(seconds: 1),
        triggerOnTables: const [
          'stock_balances',
          'sales',
          'sale_lines',
          'locations',
        ],
      )
      .asyncMap((_) => _loadPace());

  Future<StockPace> _loadPace() async {
    final stock = await _db.getAll('''
      SELECT v.product_id, b.location_id, l.name, sum(b.qty) AS qty,
             group_concat(DISTINCT v.name) AS variants,
             sum(CASE WHEN v.price_currency = 'KGS'
                 THEN b.qty * v.sale_price_minor ELSE 0 END) AS value_minor
      FROM stock_balances b
      JOIN product_variants v ON v.id = b.variant_id
      JOIN locations l ON l.id = b.location_id
      WHERE b.qty > 0
      GROUP BY v.product_id, b.location_id
    ''');
    // Дата без времени: записи бывают и с «T», и с пробелом, а начало
    // строки у них одинаковое.
    final from = _clock()
        .toUtc()
        .subtract(const Duration(days: StockPace.windowDays))
        .toIso8601String()
        .substring(0, 10);
    final sold = await _db.getAll(
      '''
      SELECT v.product_id, sum(sl.qty) AS qty
      FROM sales s
      CROSS JOIN sale_lines sl ON sl.sale_id = s.id
      JOIN product_variants v ON v.id = sl.variant_id
      WHERE s.status = 'completed' AND s.completed_at >= ?
      GROUP BY v.product_id
      ''',
      [from],
    );
    final places = <String, List<PlaceStock>>{};
    final variants = <String, Set<String>>{};
    var value = 0;
    for (final row in stock) {
      value += row['value_minor'] as int? ?? 0;
      (variants[row['product_id']! as String] ??= {}).addAll(
        (row['variants'] as String? ?? '')
            .split(',')
            .map((v) => v.trim())
            .where((v) => v.isNotEmpty),
      );
      (places[row['product_id']! as String] ??= []).add((
        locationId: row['location_id']! as String,
        name: row['name'] as String? ?? '',
        qty: row['qty']! as int,
      ));
    }
    return StockPace(
      places: places,
      variants: {
        for (final e in variants.entries) e.key: e.value.toList()..sort(),
      },
      value: Money(value, Currency.kgs),
      sold: {
        for (final row in sold)
          row['product_id']! as String: row['qty'] as int? ?? 0,
      },
    );
  }

  @override
  Stream<List<Category>> watchCategories() => _db
      .watch(
        'SELECT id, name FROM categories WHERE archived_at IS NULL '
        'ORDER BY sort_order, name',
      )
      .map(
        (rows) => [
          for (final row in rows)
            Category(id: row['id']! as String, name: row['name']! as String),
        ],
      );

  @override
  Stream<List<CustomField>> watchVariantFields() => _db
      .watch(
        'SELECT key, label, field_type, options, is_required '
        "FROM custom_fields WHERE entity = 'variant' AND archived_at IS NULL "
        'ORDER BY sort_order, label',
      )
      .map(
        (rows) => [
          for (final row in rows)
            if (!_columnFields.contains(row['key']))
              if (CustomFieldType.fromCode(row['field_type'] as String?)
                  case final type?)
                CustomField(
                  key: row['key']! as String,
                  label: row['label']! as String,
                  type: type,
                  options: switch (row['options']) {
                    final String json => [
                      for (final o in jsonDecode(json) as List<Object?>)
                        if (o is String) o,
                    ],
                    _ => const [],
                  },
                  isRequired: row['is_required'] == 1,
                ),
        ],
      );

  @override
  Stream<ProductDetails?> watchProduct(String id) => _db
      .watch(
        'SELECT 1',
        triggerOnTables: const ['products', 'product_variants', 'categories'],
      )
      .asyncMap((_) => _loadProduct(id));

  @override
  Stream<ProductStock> watchProductStock(String id) => _db
      .watch(
        'SELECT 1',
        triggerOnTables: const [
          'stock_balances',
          'serial_units',
          'product_variants',
          'locations',
        ],
      )
      .asyncMap((_) => _loadStock(id));

  /// Больше телефонов одной модели на экране не нужно: остальное — поиском.
  static const _unitLimit = 100;

  Future<ProductStock> _loadStock(String id) async {
    final balances = await _db.getAll(
      'SELECT b.variant_id, b.qty, l.name FROM product_variants v '
      'JOIN stock_balances b ON b.variant_id = v.id '
      'LEFT JOIN locations l ON l.id = b.location_id '
      'WHERE v.product_id = ? AND v.archived_at IS NULL AND b.qty > 0 '
      'ORDER BY l.name',
      [id],
    );
    final units = await _db.getAll(
      'SELECT u.id, u.variant_id, u.imei1, u.condition, u.battery_pct, '
      'u.received_at, l.name FROM product_variants v '
      'JOIN serial_units u ON u.variant_id = v.id '
      'LEFT JOIN locations l ON l.id = u.location_id '
      'WHERE v.product_id = ? AND v.archived_at IS NULL '
      "AND u.status = 'in_stock' "
      'ORDER BY u.received_at LIMIT $_unitLimit',
      [id],
    );
    final places = <String, List<(String, int)>>{};
    for (final row in balances) {
      (places[row['variant_id']! as String] ??= []).add((
        row['name'] as String? ?? '',
        row['qty']! as int,
      ));
    }
    return ProductStock(
      places: places,
      units: [
        for (final row in units)
          ModelUnit(
            id: row['id']! as String,
            variantId: row['variant_id']! as String,
            place: row['name'] as String? ?? '',
            receivedAt:
                DateTime.tryParse(row['received_at'] as String? ?? '')
                    ?.toUtc() ??
                _clock().toUtc(),
            imei: row['imei1'] as String?,
            isUsed: row['condition'] == 'used',
            batteryPct: row['battery_pct'] as int?,
          ),
      ],
    );
  }

  Future<ProductDetails?> _loadProduct(String id) async {
    final p = await _db.getOptional(
      'SELECT p.id, p.org_id, p.photo_path, p.name, p.brand, p.tracking, '
      'c.id AS category_id, '
      'c.name AS category_name '
      'FROM products p LEFT JOIN categories c ON c.id = p.category_id '
      'WHERE p.id = ? AND p.archived_at IS NULL',
      [id],
    );
    if (p == null) return null;
    final variants = await _db.getAll(
      'SELECT * FROM product_variants '
      'WHERE product_id = ? AND archived_at IS NULL '
      'ORDER BY sale_price_minor, name',
      [id],
    );
    return ProductDetails(
      id: id,
      orgId: p['org_id']! as String,
      photoPath: p['photo_path'] as String?,
      name: p['name'] as String? ?? '',
      brand: p['brand'] as String?,
      tracking: ProductTracking.fromCode(p['tracking']! as String),
      category: switch ((p['category_id'], p['category_name'])) {
        (final String cid, final String name) => Category(id: cid, name: name),
        _ => null,
      },
      variants: [for (final v in variants) _toVariant(v)],
    );
  }

  static ProductVariant _toVariant(Map<String, Object?> row) {
    final currency =
        Currency.fromCode(row['price_currency'] as String? ?? 'KGS') ??
        Currency.kgs;
    return ProductVariant(
      id: row['id']! as String,
      name: row['name'] as String? ?? '',
      salePrice: Money(row['sale_price_minor'] as int? ?? 0, currency),
      minPrice: Money(row['min_price_minor'] as int? ?? 0, currency),
      sku: row['sku'] as String?,
      barcode: row['barcode'] as String?,
      warrantyMonths: row['warranty_months'] as int?,
      attributes: switch (row['attributes']) {
        final String json when json.isNotEmpty =>
          (jsonDecode(json) as Map<String, Object?>?) ?? const {},
        _ => const {},
      },
    );
  }

  @override
  Stream<bool> watchCanEdit() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(false);
    return _db
        .watch(
          'SELECT count(*) AS n FROM memberships WHERE user_id = ? '
          "AND is_active = 1 AND role IN ('owner', 'admin')",
          parameters: [userId],
        )
        .map((rows) => (rows.first['n']! as int) > 0)
        .distinct();
  }

  @override
  Future<Result<String, CatalogFailure>> saveProduct(
    ProductDraft draft, {
    String? productId,
  }) async {
    final membership = await _membership();
    if (membership == null) return const Err(CatalogNoOrganization());
    final (orgId, canEdit) = membership;
    if (!canEdit) return const Err(CatalogNotAllowed());

    final userId = _currentUserId();
    // Время ставит устройство: изменение может уйти на сервер через
    // несколько часов, а дата должна быть моментом правки.
    final now = _clock().toUtc().toIso8601String();
    final id = productId ?? _newId();

    // Одна транзакция: товар без вариантов на устройстве не появится, а на
    // сервер изменения уйдут той же транзакцией.
    return await _db.writeTransaction((tx) async {
      if (productId == null) {
        await tx.execute(
          'INSERT INTO products (id, org_id, category_id, name, brand, '
          'tracking, created_by, created_at, updated_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            id,
            orgId,
            draft.categoryId,
            draft.name,
            draft.brand,
            draft.tracking.code,
            userId,
            now,
            now,
          ],
        );
      } else {
        final exists = await tx.getOptional(
          'SELECT 1 FROM products WHERE id = ? AND archived_at IS NULL',
          [id],
        );
        if (exists == null) return const Err(ProductNotFound());
        // Способ учёта после создания не меняем: у телефонов уже могут
        // быть единицы с IMEI.
        await tx.execute(
          'UPDATE products SET category_id = ?, name = ?, brand = ?, '
          'updated_at = ? WHERE id = ?',
          [draft.categoryId, draft.name, draft.brand, now, id],
        );
      }

      final existing = {
        for (final row in await tx.getAll(
          'SELECT id FROM product_variants '
          'WHERE product_id = ? AND archived_at IS NULL',
          [id],
        ))
          row['id']! as String,
      };
      for (final v in draft.variants) {
        final values = [
          v.name,
          v.sku,
          v.barcode,
          jsonEncode(v.attributes),
          v.salePrice.currency.code,
          v.salePrice.amountMinor,
          v.minPrice.amountMinor,
          v.warrantyMonths,
          now,
        ];
        if (v.id case final variantId? when existing.remove(variantId)) {
          await tx.execute(
            'UPDATE product_variants SET name = ?, sku = ?, barcode = ?, '
            'attributes = ?, price_currency = ?, sale_price_minor = ?, '
            'min_price_minor = ?, warranty_months = ?, updated_at = ? '
            'WHERE id = ?',
            [...values, variantId],
          );
        } else {
          await tx.execute(
            'INSERT INTO product_variants (name, sku, barcode, attributes, '
            'price_currency, sale_price_minor, min_price_minor, '
            'warranty_months, updated_at, id, org_id, product_id, '
            'created_by, created_at) '
            'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [...values, _newId(), orgId, id, userId, now],
          );
        }
      }
      // Удалённые из формы варианты — в архив, а не DELETE: на них
      // ссылаются продажи и единицы склада.
      for (final variantId in existing) {
        await tx.execute(
          'UPDATE product_variants SET archived_at = ?, updated_at = ? '
          'WHERE id = ?',
          [now, now, variantId],
        );
      }
      return Ok(id);
    });
  }

  @override
  Future<Result<void, CatalogFailure>> archiveProduct(String productId) async {
    final membership = await _membership();
    if (membership == null) return const Err(CatalogNoOrganization());
    if (!membership.$2) return const Err(CatalogNotAllowed());
    final now = _clock().toUtc().toIso8601String();
    await _db.execute(
      'UPDATE products SET archived_at = ?, updated_at = ? '
      'WHERE id = ? AND archived_at IS NULL',
      [now, now, productId],
    );
    return const Ok(null);
  }

  @override
  Future<Result<void, CatalogFailure>> setPrices(List<PriceEdit> edits) async {
    final membership = await _membership();
    if (membership == null) return const Err(CatalogNoOrganization());
    if (!membership.$2) return const Err(CatalogNotAllowed());
    final now = _clock().toUtc().toIso8601String();
    await _db.writeTransaction((tx) async {
      for (final edit in edits) {
        await tx.execute(
          'UPDATE product_variants SET sale_price_minor = ?, '
          'min_price_minor = min(min_price_minor, ?), updated_at = ? '
          'WHERE id = ? AND price_currency = ?',
          [
            edit.to.amountMinor,
            edit.to.amountMinor,
            now,
            edit.variantId,
            edit.to.currency.code,
          ],
        );
      }
    });
    return const Ok(null);
  }

  @override
  Future<Result<void, CatalogFailure>> setPhoto(
    String productId,
    String? photoPath,
  ) async {
    final membership = await _membership();
    if (membership == null) return const Err(CatalogNoOrganization());
    if (!membership.$2) return const Err(CatalogNotAllowed());
    await _db.execute(
      'UPDATE products SET photo_path = ?, updated_at = ? WHERE id = ?',
      [photoPath, _clock().toUtc().toIso8601String(), productId],
    );
    return const Ok(null);
  }

  @override
  Future<Result<Category, CatalogFailure>> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > Category.maxNameLength) {
      return const Err(CategoryNameInvalid());
    }
    final membership = await _membership();
    if (membership == null) return const Err(CatalogNoOrganization());
    final (orgId, canEdit) = membership;
    if (!canEdit) return const Err(CatalogNotAllowed());
    final now = _clock().toUtc().toIso8601String();
    final id = _newId();
    await _db.writeTransaction((tx) async {
      final last = await tx.get(
        'SELECT coalesce(max(sort_order), 0) AS n FROM categories',
      );
      await tx.execute(
        'INSERT INTO categories (id, org_id, name, sort_order, created_at, '
        'updated_at) VALUES (?, ?, ?, ?, ?, ?)',
        [id, orgId, trimmed, (last['n']! as int) + 1, now, now],
      );
    });
    return Ok(Category(id: id, name: trimmed));
  }

  /// Организация пользователя и право менять каталог.
  Future<(String, bool)?> _membership() async {
    final userId = _currentUserId();
    if (userId == null) return null;
    // Пока одна организация на пользователя.
    final row = await _db.getOptional(
      'SELECT org_id, role FROM memberships '
      'WHERE user_id = ? AND is_active = 1 ORDER BY created_at LIMIT 1',
      [userId],
    );
    if (row == null) return null;
    return (row['org_id']! as String, row['role'] != 'seller');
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
      categoryId: row['category_id'] as String?,
      // SQLite не умеет lower() для кириллицы: приводим в Dart.
      searchText: [
        row['name'],
        row['brand'],
        row['haystack'],
      ].whereType<String>().join(' ').toLowerCase(),
      photoPath: row['photo_path'] as String?,
      onHand: row['on_hand'] as int? ?? 0,
      oldestReceivedAt: switch (row['oldest_received_at']) {
        final String at => DateTime.tryParse(at),
        _ => null,
      },
      tradeInCount: row['trade_ins'] as int? ?? 0,
      minPrice: minPriceMinor != null && currency != null && singleCurrency
          ? Money(minPriceMinor, currency)
          : null,
    );
  }
}
