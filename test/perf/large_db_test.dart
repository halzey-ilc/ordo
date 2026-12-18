// Нагрузочный тест на большой базе: 10 000 товаров, 20 000 телефонов,
// 50 000 чеков. Медленный, поэтому запускается только явно:
//   ORDO_PERF=1 flutter test test/perf
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/catalog/data/powersync_catalog_repository.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/stock/data/powersync_stock_repository.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _products = 10000;
const _units = 20000;
const _sales = 50000;

/// Числа 1..n для генерации строк одним запросом.
String _range(int n) =>
    'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
    'WHERE i < $n)';

/// Время ISO на i-ю секунду назад, раскиданное по году.
const _ago =
    "strftime('%Y-%m-%dT%H:%M:%SZ', 'now', '-' || (i % 365) || ' days', "
    "'-' || (i % 80000) || ' seconds')";

Future<void> _seed(PowerSyncDatabase db) async {
  await db.writeTransaction((tx) async {
    await tx.execute(
      "INSERT INTO ps_data__organizations (id, data) VALUES ('o1', "
      "json_object('name', 'Магазин', 'base_currency', 'KGS'))",
    );
    await tx.execute(
      'INSERT INTO ps_data__locations (id, data) VALUES '
      "('l1', json_object('org_id', 'o1', 'name', 'ЦУМ', 'is_active', 1)), "
      "('l2', json_object('org_id', 'o1', 'name', 'Бишкек Парк', "
      "'is_active', 1))",
    );
    await tx.execute(
      "INSERT INTO ps_data__memberships (id, data) VALUES ('m1', "
      "json_object('org_id', 'o1', 'user_id', 'u1', 'role', 'owner', "
      "'is_active', 1))",
    );
    await tx.execute(
      '${_range(_products)} INSERT INTO ps_data__products (id, data) '
      "SELECT 'p' || i, json_object('org_id', 'o1', 'name', "
      "'Товар номер ' || i, 'brand', 'Бренд ' || (i % 50), 'tracking', "
      "CASE WHEN i % 5 = 0 THEN 'serial' ELSE 'quantity' END, "
      "'created_at', '2026-01-01T00:00:00Z') FROM n",
    );
    await tx.execute(
      '${_range(_products)} INSERT INTO ps_data__product_variants (id, data) '
      "SELECT 'v' || i, json_object('org_id', 'o1', 'product_id', 'p' || i, "
      "'name', 'Вариант ' || (i % 7), 'sku', 'SKU-' || i, 'barcode', "
      "printf('46%011d', i), 'price_currency', 'KGS', 'sale_price_minor', "
      "100000 + i * 10, 'min_price_minor', 90000 + i * 10, "
      "'created_at', '2026-01-01T00:00:00Z') FROM n",
    );
    await tx.execute(
      '${_range(_products)} INSERT INTO ps_data__stock_balances (id, data) '
      "SELECT 'b' || i, json_object('org_id', 'o1', 'location_id', "
      "CASE WHEN i % 2 = 0 THEN 'l1' ELSE 'l2' END, 'variant_id', 'v' || i, "
      "'qty', i % 40) FROM n",
    );
    await tx.execute(
      '${_range(_units)} INSERT INTO ps_data__serial_units (id, data) '
      "SELECT 'u' || i, json_object('org_id', 'o1', 'variant_id', "
      "'v' || ((i % 2000) * 5 + 5), 'location_id', "
      "CASE WHEN i % 2 = 0 THEN 'l1' ELSE 'l2' END, 'imei1', "
      "printf('35%013d', i), 'status', CASE WHEN i % 3 = 0 THEN 'sold' "
      "ELSE 'in_stock' END, 'received_at', $_ago) FROM n",
    );
    await tx.execute(
      '${_range(_sales)} INSERT INTO ps_data__sales (id, data) '
      "SELECT 's' || i, json_object('org_id', 'o1', 'location_id', "
      "CASE WHEN i % 2 = 0 THEN 'l1' ELSE 'l2' END, 'status', 'completed', "
      "'currency', 'KGS', 'subtotal_minor', 300000, 'total_minor', 300000, "
      "'completed_at', $_ago, 'created_at', $_ago) FROM n",
    );
    for (final k in [1, 2]) {
      await tx.execute(
        '${_range(_sales)} INSERT INTO ps_data__sale_lines (id, data) '
        "SELECT 'sl$k-' || i, json_object('org_id', 'o1', 'sale_id', "
        "'s' || i, 'variant_id', 'v' || ((i * $k) % $_products + 1), "
        "'qty', 1, 'currency', 'KGS', 'unit_price_minor', 150000, "
        "'discount_minor', 0, 'total_minor', 150000, 'created_at', $_ago) "
        'FROM n',
      );
      await tx.execute(
        '${_range(_sales)} INSERT INTO ps_data__sale_line_costs (id, data) '
        "SELECT 'sl$k-' || i, json_object('org_id', 'o1', "
        "'unit_cost_minor', 100000, 'currency', 'KGS', 'source', 'average') "
        'FROM n',
      );
    }
    await tx.execute(
      '${_range(_sales)} INSERT INTO ps_data__payments (id, data) '
      "SELECT 'pay' || i, json_object('org_id', 'o1', 'sale_id', 's' || i, "
      "'method', CASE WHEN i % 3 = 0 THEN 'mbank' ELSE 'cash' END, "
      "'amount_minor', 300000, 'currency', 'KGS', 'created_at', $_ago) "
      'FROM n',
    );
  });
}

void main() {
  final enabled = Platform.environment['ORDO_PERF'] == '1';

  test(
    'большая база: скан, поиск, история, итоги, продажа',
    () async {
      final dir = await Directory.systemTemp.createTemp('ordo_perf_');
      final db = PowerSyncDatabase(
        schema: ordoSchema,
        path: '${dir.path}/perf.db',
      );
      await db.initialize();
      final seed = Stopwatch()..start();
      await _seed(db);
      // Отчёт о замерах читает человек в консоли.
      // ignore: avoid_print
      print('Заполнение базы: ${seed.elapsedMilliseconds} мс');

      var ids = 0;
      String newId() => 'new-${++ids}';
      final stock = PowerSyncStockRepository(
        db: db,
        currentUserId: () => 'u1',
        newId: newId,
      );
      final catalog = PowerSyncCatalogRepository(
        db: db,
        currentUserId: () => 'u1',
      );
      final shifts = PowerSyncShiftRepository(
        db: db,
        currentUserId: () => 'u1',
        newId: newId,
      );
      final sales = PowerSyncSaleRepository(
        db: db,
        currentUserId: () => 'u1',
        seesCosts: () => Stream.value(true),
        newId: newId,
      );

      final results = <String, int>{};
      Future<T> measure<T>(String name, Future<T> Function() run) async {
        final watch = Stopwatch()..start();
        final value = await run();
        results[name] = watch.elapsedMilliseconds;
        return value;
      }

      // Первый скан прогревает кэш каталога, дальше — как в серии сканов.
      await measure(
        'Скан штрихкода, первый',
        () => stock.lookup('4600000005000'),
      );
      await measure('Скан штрихкода, 100 подряд', () async {
        for (var i = 1; i <= 100; i++) {
          await stock.lookup('46${(i * 97).toString().padLeft(11, '0')}');
        }
      });
      await measure(
        'Скан IMEI',
        () => stock.lookup('35${'1001'.padLeft(13, '0')}'),
      );
      // В приложении каталог читается в фоне при старте (warmUp): человек
      // этого не ждёт. Здесь — сколько длится сам прогрев.
      await measure(
        'Прогрев каталога (в фоне)',
        () => stock.searchVariants(''),
      );
      await measure(
        'Поиск товара в кассе, первый',
        () => stock.searchVariants('номер 98'),
      );
      await measure(
        'Поиск товара в кассе',
        () => stock.searchVariants('номер 99'),
      );
      final all = await measure(
        'Каталог: весь список',
        () => catalog.watchProducts().first,
      );
      expect(all.length, _products);
      await measure('Каталог: поиск', () async {
        final words = CatalogProduct.searchWords('бренд 7');
        return [
          for (final p in all)
            if (p.matches(words)) p,
        ];
      });
      final now = DateTime.now();
      final week = await measure(
        'История чеков за неделю',
        () => shifts
            .watchSales(
              from: DateTime(now.year, now.month, now.day - 6),
              locationId: 'l1',
            )
            .first,
      );
      expect(week, isNotEmpty);
      await measure('Открыть чек', () => shifts.watchSale('s50000').first);
      await measure(
        'Итоги за день',
        () => sales
            .watchStats(from: DateTime(now.year, now.month, now.day), days: 1)
            .first,
      );
      await measure(
        'Итоги за 30 дней',
        () => sales
            .watchStats(
              from: DateTime(now.year, now.month, now.day - 29),
              days: 30,
            )
            .first,
      );
      await measure(
        'Лидеры за 30 дней',
        () => sales
            .watchLeaders(from: DateTime(now.year, now.month, now.day - 29))
            .first,
      );
      await measure('Темп продаж склада', () => catalog.watchStockPace().first);
      final variant =
          (await stock.lookup('4600000000002') as VariantMatch).variant;
      final draft = SaleDraft.create(
        lines: [CartLine(variant: variant, unitPrice: variant.salePrice)],
        payments: {PaymentMethod.cash: variant.salePrice},
        allowBelowMin: false,
      ).valueOrNull!;
      const location = WorkLocation(id: 'l1', orgId: 'o1', name: 'ЦУМ');
      final sold = await measure(
        'Провести продажу',
        () => sales.completeSale(location, draft),
      );
      expect(sold.isOk, isTrue);

      // Отчёт о замерах читает человек в консоли.
      // ignore: avoid_print
      print(
        [
          for (final MapEntry(:key, :value) in results.entries)
            '${key.padRight(30)} $value мс',
        ].join('\n'),
      );

      // Пороги для компьютера; телефон медленнее в 3–5 раз. Цель — чтобы
      // на телефоне всё укладывалось примерно в 300 мс.
      expect(results['Скан штрихкода, 100 подряд']! / 100, lessThan(20));
      expect(results['История чеков за неделю'], lessThan(300));
      expect(results['Провести продажу'], lessThan(150));
      expect(results['Каталог: поиск'], lessThan(50));
      expect(results['Поиск товара в кассе'], lessThan(50));
      expect(results['Поиск товара в кассе, первый'], lessThan(50));
      expect(results['Лидеры за 30 дней'], lessThan(400));

      await stock.dispose();
      await db.close();
      await dir.delete(recursive: true);
    },
    skip: enabled ? false : 'ORDO_PERF=1 для запуска',
    timeout: Timeout.none,
  );
}
