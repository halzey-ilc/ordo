import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/spreadsheet/domain/workbook.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:powersync/powersync.dart';

/// Вариант из файла, сопоставленный с каталогом.
final class _PlannedVariant {
  new(this.first);

  final ImportRow first;
  final rows = <ImportRow>[];

  /// `null` — варианта ещё нет, его создаст импорт.
  StockVariant? existing;
}

final class _PlannedProduct {
  new(this.name);

  final String name;
  final variants = <String, _PlannedVariant>{};

  /// `null` — новый товар.
  String? existingId;
  bool get serial => variants.values.any((v) => v.first.serial);
}

/// Что сделает импорт: показывается перед подтверждением.
final class ImportPlan {
  new _(this._products, this.errors, this.skippedImeis);

  final List<_PlannedProduct> _products;
  final List<ImportError> errors;

  /// IMEI, которые уже числятся на складе: их не принимаем второй раз.
  final int skippedImeis;

  int get newProducts => _products.where((p) => p.existingId == null).length;

  int get newVariants => _products.fold(
    0,
    (s, p) => s + p.variants.values.where((v) => v.existing == null).length,
  );

  int get matched => _products.fold(
    0,
    (s, p) => s + p.variants.values.where((v) => v.existing != null).length,
  );

  /// Сколько штук придёт на склад: аксессуары количеством, телефоны по IMEI.
  int get incoming => _products.fold(
    0,
    (s, p) =>
        s +
        p.variants.values.fold(
          0,
          (s2, v) => s2 + v.rows.fold(0, (s3, r) => s3 + _receiptQty(r)),
        ),
  );

  bool get isEmpty => newProducts == 0 && newVariants == 0 && incoming == 0;
}

/// У телефона без IMEI количество не принимаем: нельзя продать телефон,
/// которого нельзя найти по IMEI.
int _receiptQty(ImportRow r) => r.serial ? (r.imei == null ? 0 : 1) : r.qty;

/// Итог импорта.
final class ImportResult {
  const new({
    required this.products,
    required this.received,
    this.receiptFailure,
  });

  final int products;
  final int received;
  final StockFailure? receiptFailure;
}

/// Выгрузка и загрузка Excel поверх локальной базы: работает без сети.
final class SpreadsheetService {
  const new({required this._db, required this._catalog, required this._stock});

  final PowerSyncDatabase _db;
  final CatalogRepository _catalog;
  final StockRepository _stock;

  /// Остатки: аксессуары строкой на точку, телефоны строкой на IMEI.
  /// [locationId] `null` — все доступные точки.
  Future<List<StockRow>> stockRows({
    required bool withCost,
    String? locationId,
  }) async {
    final where = locationId == null ? '' : 'AND b.location_id = ?';
    final goods = await _db.getAll(
      '''
      SELECT $variantColumns, v.sku, b.qty, l.name AS location_name,
             c.avg_cost_minor
      FROM stock_balances b
      JOIN product_variants v ON v.id = b.variant_id
      JOIN products p ON p.id = v.product_id
      JOIN locations l ON l.id = b.location_id
      LEFT JOIN variant_costs c ON c.id = v.id
      WHERE p.tracking <> 'serial' AND b.qty <> 0 $where
      ORDER BY p.name, v.name, l.name
      ''',
      [?locationId],
    );
    final unitWhere = locationId == null ? '' : 'AND u.location_id = ?';
    final units = await _db.getAll(
      '''
      SELECT $variantColumns, v.sku, u.imei1, u.serial_number,
             l.name AS location_name, c.cost_minor, c.currency AS cost_currency
      FROM serial_units u
      JOIN product_variants v ON v.id = u.variant_id
      JOIN products p ON p.id = v.product_id
      JOIN locations l ON l.id = u.location_id
      LEFT JOIN serial_unit_costs c ON c.id = u.id
      WHERE u.status = 'in_stock' $unitWhere
      ORDER BY p.name, v.name, l.name
      ''',
      [?locationId],
    );
    StockRow row(
      Map<String, Object?> r, {
      required int qty,
      Money? cost,
      String? imei,
    }) {
      final v = variantFromRow(r);
      return StockRow(
        product: v.productName,
        variant: v.variantName,
        serial: v.isSerial,
        salePrice: v.salePrice,
        minPrice: v.minPrice,
        qty: qty,
        barcode: v.barcode,
        sku: r['sku'] as String?,
        cost: withCost ? cost : null,
        imei: imei,
        location: r['location_name'] as String?,
      );
    }

    return [
      for (final r in goods)
        row(
          r,
          qty: r['qty']! as int,
          cost: switch (r['avg_cost_minor']) {
            final int c => Money(c, Currency.kgs),
            _ => null,
          },
        ),
      for (final r in units)
        row(
          r,
          qty: 1,
          imei: r['imei1'] as String? ?? r['serial_number'] as String?,
          cost: switch ((
            r['cost_minor'],
            Currency.fromCode(r['cost_currency'] as String? ?? ''),
          )) {
            (final int c, final Currency cur) => Money(c, cur),
            _ => null,
          },
        ),
    ];
  }

  /// Позиции чеков начиная с [from], без отменённых. Возвраты уменьшают
  /// количество и сумму строки.
  Future<List<SaleRow>> saleRows(
    DateTime from, {
    DateTime? to,
    String? locationId,
  }) async {
    final until = to == null ? '' : 'AND s.completed_at < ?';
    final where = locationId == null ? '' : 'AND s.location_id = ?';
    final rows = await _db.getAll(
      '''
      SELECT s.id AS sale_id, s.completed_at, l.name AS location_name,
             pr.full_name AS seller, sl.qty, sl.total_minor, sl.currency,
             p.name AS product_name, v.name AS variant_name, u.imei1,
             (SELECT coalesce(sum(rl.qty), 0) FROM refund_lines rl
              WHERE rl.sale_line_id = sl.id) AS refunded_qty,
             (SELECT coalesce(sum(rl.amount_minor), 0) FROM refund_lines rl
              WHERE rl.sale_line_id = sl.id) AS refunded_minor,
             (SELECT group_concat(DISTINCT method) FROM payments
              WHERE sale_id = s.id) AS methods
      FROM sales s
      JOIN sale_lines sl ON sl.sale_id = s.id
      JOIN product_variants v ON v.id = sl.variant_id
      JOIN products p ON p.id = v.product_id
      LEFT JOIN serial_units u ON u.id = sl.serial_unit_id
      LEFT JOIN locations l ON l.id = s.location_id
      LEFT JOIN profiles pr ON pr.id = s.seller_id
      WHERE s.status = 'completed' AND s.completed_at >= ? $until $where
      ORDER BY s.completed_at
      ''',
      [
        from.toUtc().toIso8601String(),
        ?to?.toUtc().toIso8601String(),
        ?locationId,
      ],
    );
    return [
      for (final r in rows)
        if ((r['qty']! as int) > (r['refunded_qty']! as int))
          SaleRow(
            at: DateTime.parse(r['completed_at']! as String),
            receipt: (r['sale_id']! as String).substring(0, 8).toUpperCase(),
            title: switch (r['variant_name']) {
              final String v when v.isNotEmpty => '${r['product_name']} · $v',
              _ => r['product_name'] as String? ?? '',
            },
            qty: (r['qty']! as int) - (r['refunded_qty']! as int),
            total: Money(
              (r['total_minor']! as int) - (r['refunded_minor']! as int),
              Currency.fromCode(r['currency'] as String? ?? '') ?? Currency.kgs,
            ),
            methods: r['methods'] as String? ?? '',
            imei: r['imei1'] as String?,
            location: r['location_name'] as String?,
            seller: r['seller'] as String?,
          ),
    ];
  }

  /// Сопоставляет строки файла с каталогом: по штрихкоду, артикулу или
  /// названию товара и варианта. Ничего не пишет.
  Future<ImportPlan> plan(ImportSheet sheet) async {
    final catalog = await _db.getAll(
      'SELECT $variantColumns, v.sku $variantFrom',
    );
    final byCode = <String, StockVariant>{};
    final byName = <String, StockVariant>{};
    final productIds = <String, String>{};
    for (final r in catalog) {
      final v = variantFromRow(r);
      if (v.barcode case final b? when b.isNotEmpty) byCode[b] = v;
      if (r['sku'] case final String s when s.isNotEmpty) byCode[s] = v;
      byName['${v.productName.toLowerCase()}|${v.variantName.toLowerCase()}'] =
          v;
      productIds[v.productName.toLowerCase()] = v.productId;
    }
    final onHand = <String>{};
    for (final r in await _db.getAll(
      'SELECT imei1, imei2 FROM serial_units '
      "WHERE status IN ('in_stock', 'reserved', 'in_transfer')",
    )) {
      for (final i in [r['imei1'], r['imei2']]) {
        if (i is String) onHand.add(i);
      }
    }

    final products = <String, _PlannedProduct>{};
    final errors = [...sheet.errors];
    var skipped = 0;
    for (final row in sheet.rows) {
      if (row.imei case final imei? when onHand.contains(imei.value)) {
        skipped++;
        continue;
      }
      final existing =
          (row.barcode == null ? null : byCode[row.barcode]) ??
          (row.sku == null ? null : byCode[row.sku]) ??
          byName[row.key];
      final productName = existing?.productName ?? row.product;
      final product = products.putIfAbsent(
        productName.toLowerCase(),
        () =>
            _PlannedProduct(productName)
              ..existingId = productIds[productName.toLowerCase()],
      );
      final key = existing?.variantId ?? row.key;
      final planned = product.variants.putIfAbsent(
        key,
        () => _PlannedVariant(row)..existing = existing,
      );
      if (planned.existing == null && row.salePrice == null) {
        errors.add(ImportError(row.line, ImportIssue.badPrice));
        continue;
      }
      planned.rows.add(row);
    }
    // Новый вариант у существующего товара в Релизе 1 не добавляем: правка
    // товара заменяет весь список вариантов, это делается в редакторе.
    for (final p in products.values) {
      if (p.existingId == null) continue;
      p.variants.removeWhere((_, v) {
        if (v.existing != null) return false;
        for (final r in v.rows) {
          errors.add(ImportError(r.line, ImportIssue.newVariantOfExisting));
        }
        return true;
      });
    }
    products.removeWhere((_, p) => p.variants.isEmpty);
    errors.sort((a, b) => a.line.compareTo(b.line));
    return ImportPlan._(products.values.toList(), errors, skipped);
  }

  /// Создаёт новые товары и проводит один приход в [location].
  Future<Result<ImportResult, CatalogFailure>> apply(
    ImportPlan plan,
    WorkLocation location,
  ) async {
    var created = 0;
    for (final p in plan._products) {
      if (p.existingId != null) continue;
      final variants = <VariantDraft>[];
      for (final v in p.variants.values) {
        final r = v.first;
        final draft = VariantDraft.create(
          name: p.variants.length == 1 && r.variant.isEmpty ? '' : r.variant,
          salePrice: r.salePrice!,
          minPrice: r.minPrice,
          sku: r.sku,
          barcode: r.barcode,
        );
        switch (draft) {
          case Ok(:final value):
            variants.add(value);
          case Err(:final failure):
            return Err(failure);
        }
      }
      final product = ProductDraft.create(
        name: p.name,
        tracking: p.serial ? ProductTracking.serial : ProductTracking.quantity,
        variants: variants,
      );
      final ProductDraft draft;
      switch (product) {
        case Ok(:final value):
          draft = value;
        case Err(:final failure):
          return Err(failure);
      }
      final saved = await _catalog.saveProduct(draft);
      switch (saved) {
        case Ok(:final value):
          created++;
          p.existingId = value;
          final rows = await _db.getAll(
            'SELECT $variantColumns $variantFrom AND p.id = ?',
            [value],
          );
          for (final v in p.variants.values) {
            final name = v.first.variant.toLowerCase();
            for (final r in rows) {
              final sv = variantFromRow(r);
              if (sv.variantName.toLowerCase() == name ||
                  p.variants.length == 1) {
                v.existing = sv;
              }
            }
          }
        case Err(:final failure):
          return Err(failure);
      }
    }

    final lines = <ReceiptLine>[];
    for (final p in plan._products) {
      for (final v in p.variants.values) {
        final variant = v.existing;
        if (variant == null) continue;
        for (final r in v.rows) {
          if (_receiptQty(r) == 0) continue;
          lines.add(
            variant.isSerial
                ? ReceiptLine(variant: variant, imei1: r.imei, unitCost: r.cost)
                : ReceiptLine(variant: variant, qty: r.qty, unitCost: r.cost),
          );
        }
      }
    }
    if (lines.isEmpty) {
      return Ok(ImportResult(products: created, received: 0));
    }
    final receipt = await _stock.postReceipt(location, lines);
    return Ok(
      ImportResult(
        products: created,
        received: receipt.isOk ? lines.fold(0, (s, l) => s + l.qty) : 0,
        receiptFailure: receipt.failureOrNull,
      ),
    );
  }
}
