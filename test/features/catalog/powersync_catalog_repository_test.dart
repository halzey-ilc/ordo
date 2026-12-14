import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/catalog/data/powersync_catalog_repository.dart';
import 'package:ordo/features/catalog/domain/price_edit.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _org = '20000000-0000-0000-0000-000000000001';
const _user = '10000000-0000-0000-0000-000000000001';

Money _som(int som) => Money.major(som, Currency.kgs);

VariantDraft _variant(
  String name,
  int som, {
  String? id,
  int? min,
  String? barcode,
  Map<String, Object?> attributes = const {},
}) => VariantDraft.create(
  id: id,
  name: name,
  salePrice: _som(som),
  minPrice: min == null ? null : _som(min),
  barcode: barcode,
  attributes: attributes,
).valueOrNull!;

ProductDraft _product(
  String name,
  List<VariantDraft> variants, {
  String? brand,
  String? categoryId,
  ProductTracking tracking = .quantity,
}) => ProductDraft.create(
  name: name,
  brand: brand,
  categoryId: categoryId,
  tracking: tracking,
  variants: variants,
).valueOrNull!;

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncCatalogRepository repository;
  var ids = 0;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_catalog_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    ids = 0;
    repository = PowerSyncCatalogRepository(
      db: db,
      currentUserId: () => _user,
      newId: () => 'id-${++ids}',
      clock: () => DateTime.utc(2026, 12, 5, 10),
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  // Членство в настоящем приложении приходит с сервера; здесь пишем его
  // напрямую и убираем из очереди отправки.
  Future<void> addMembership([String role = 'owner']) async {
    await db.execute(
      'INSERT INTO memberships (id, org_id, user_id, role, is_active) '
      "VALUES ('m1', ?, ?, ?, 1)",
      [_org, _user, role],
    );
    await (await db.getNextCrudTransaction())!.complete();
  }

  Future<void> clearQueue() async {
    for (
      var tx = await db.getNextCrudTransaction();
      tx != null;
      tx = await db.getNextCrudTransaction()
    ) {
      await tx.complete();
    }
  }

  test('без организации на устройстве товар не создаётся', () async {
    final result = await repository.saveProduct(
      _product('Чехол', [_variant('', 900)]),
    );

    expect(result.failureOrNull, isA<CatalogNoOrganization>());
    expect(await db.getAll('SELECT * FROM products'), isEmpty);
  });

  test('продавец каталог не меняет', () async {
    await addMembership('seller');

    final result = await repository.saveProduct(
      _product('Чехол', [_variant('', 900)]),
    );

    expect(result.failureOrNull, isA<CatalogNotAllowed>());
    expect(await repository.watchCanEdit().first, isFalse);
  });

  test('товар с вариантами уходит в очередь одной транзакцией', () async {
    await addMembership();

    final result = await repository.saveProduct(
      _product('iPhone 15', brand: 'Apple', tracking: .serial, [
        _variant('128 ГБ', 67990, min: 65000, attributes: {'color': 'чёрный'}),
        _variant('256 ГБ', 78990),
      ]),
    );

    expect(result.valueOrNull, 'id-1');
    final tx = (await db.getNextCrudTransaction())!;
    expect(tx.crud.map((e) => '${e.op.toJson()} ${e.table}/${e.id}'), [
      'PUT products/id-1',
      'PUT product_variants/id-2',
      'PUT product_variants/id-3',
    ]);
    final first = CrudUploader.decodeJsonColumns(tx.crud[1].opData);
    expect(first, containsPair('sale_price_minor', 6799000));
    expect(first, containsPair('min_price_minor', 6500000));
    // jsonb уходит объектом, а не строкой.
    expect(first['attributes'], {'color': 'чёрный'});
    // Без минимальной цены скидки нет: минимум равен рознице.
    expect(tx.crud[2].opData, containsPair('min_price_minor', 7899000));
  });

  test(
    'правка: варианты обновляются, новые добавляются, убранные — в архив',
    () async {
      await addMembership();
      await repository.saveProduct(
        _product('Чехол', [
          _variant('Прозрачный', 900),
          _variant('Чёрный', 900),
        ]),
      );
      await clearQueue();

      await repository.saveProduct(
        productId: 'id-1',
        _product('Чехол MagSafe', [
          _variant('Прозрачный', 1200, id: 'id-2'),
          _variant('Синий', 1000),
        ]),
      );

      final details = (await repository.watchProduct('id-1').first)!;
      expect(details.name, 'Чехол MagSafe');
      expect(details.variants.map((v) => (v.name, v.salePrice)), [
        ('Синий', _som(1000)),
        ('Прозрачный', _som(1200)),
      ]);
      final archived = await db.get(
        "SELECT archived_at FROM product_variants WHERE id = 'id-3'",
      );
      expect(archived['archived_at'], isNotNull);
    },
  );

  test(
    'поиск по кириллице без учёта регистра, по штрихкоду и категории',
    () async {
      await addMembership();
      final phones = (await repository.addCategory('Смартфоны')).valueOrNull!;
      await repository.saveProduct(
        _product('iPhone 15', categoryId: phones.id, [_variant('', 67990)]),
      );
      await repository.saveProduct(
        _product('Чехол силиконовый', [
          _variant('', 900, barcode: '4600000000017'),
        ]),
      );

      Future<List<String>> names({String query = '', String? category}) async =>
          [
            for (final p in await repository.watchProducts().first)
              if (p.matches(CatalogProduct.searchWords(query)) &&
                  (category == null || p.categoryId == category))
                p.name,
          ];

      expect(await names(query: 'ЧЕХОЛ'), ['Чехол силиконовый']);
      expect(await names(query: '4600000000017'), ['Чехол силиконовый']);
      expect(await names(query: 'iphone 15'), ['iPhone 15']);
      expect(await names(category: phones.id), ['iPhone 15']);
      expect(await names(), hasLength(2));
    },
  );

  test('новая цена опускает и минимальную; продавцу нельзя', () async {
    await addMembership();
    final id = (await repository.saveProduct(
      _product('iPhone 13', [_variant('128 ГБ', 52900, min: 51000)]),
    )).valueOrNull!;
    final before = (await repository.watchProduct(id).first)!.variants.single;
    final edit = PriceEdit(
      variantId: before.id,
      title: '',
      from: _som(52900),
      to: _som(50000),
    );
    expect((await repository.setPrices([edit])).isOk, isTrue);
    final after = (await repository.watchProduct(id).first)!.variants.single;
    expect(after.salePrice, _som(50000));
    expect(after.minPrice, _som(50000));

    await db.execute("UPDATE memberships SET role = 'seller'");
    expect((await repository.setPrices([edit])).isOk, isFalse);
  });

  test('архив убирает товар из каталога', () async {
    await addMembership();
    await repository.saveProduct(_product('Чехол', [_variant('', 900)]));

    await repository.archiveProduct('id-1');

    expect(await repository.watchProducts().first, isEmpty);
    expect(await repository.watchProduct('id-1').first, isNull);
  });

  test('кастомные поля вариантов без тех, что уже колонки', () async {
    await db.execute(
      'INSERT INTO custom_fields '
      '(id, org_id, entity, key, label, field_type, options, sort_order) '
      "VALUES ('f1', ?, 'variant', 'warranty_months', 'Гарантия', "
      "'number', '[]', 1), "
      "('f2', ?, 'variant', 'color', 'Цвет', 'select', "
      '\'["чёрный","белый"]\', 2), '
      "('f3', ?, 'serial_unit', 'battery_pct', 'АКБ', 'percent', '[]', 3)",
      [_org, _org, _org],
    );

    final fields = await repository.watchVariantFields().first;

    expect(fields.single.key, 'color');
    expect(fields.single.type, CustomFieldType.select);
    expect(fields.single.options, ['чёрный', 'белый']);
  });

  test('у товара с вариантами в разных валютах нет общей цены', () async {
    await db.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p', ?, 'iPhone', 'serial')",
      [_org],
    );
    await db.execute(
      'INSERT INTO product_variants '
      '(id, org_id, product_id, price_currency, sale_price_minor) VALUES '
      "('v1', ?, 'p', 'KGS', 100), ('v2', ?, 'p', 'USD', 10)",
      [_org, _org],
    );

    final list = await repository.watchProducts().first;

    expect(list.single.variantCount, 2);
    expect(list.single.minPrice, isNull);
  });
  test('остаток, самая старая единица и trade-in по товару', () async {
    await db.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p', ?, 'iPhone 13', 'serial')",
      [_org],
    );
    await db.execute(
      'INSERT INTO product_variants '
      '(id, org_id, product_id, price_currency, sale_price_minor) VALUES '
      "('v1', ?, 'p', 'KGS', 100), ('v2', ?, 'p', 'KGS', 200)",
      [_org, _org],
    );
    await db.execute(
      'INSERT INTO stock_balances (id, org_id, location_id, variant_id, qty) '
      "VALUES ('b1', ?, 'l1', 'v1', 2), ('b2', ?, 'l2', 'v2', 1)",
      [_org, _org],
    );
    await db.execute(
      'INSERT INTO serial_units '
      '(id, org_id, variant_id, condition, status, received_at) VALUES '
      "('u1', ?, 'v1', 'new', 'in_stock', '2026-10-01T10:00:00Z'), "
      "('u2', ?, 'v1', 'used', 'in_stock', '2026-11-20T10:00:00Z'), "
      "('u3', ?, 'v2', 'used', 'sold', '2026-09-01T10:00:00Z')",
      [_org, _org, _org],
    );

    final product = (await repository.watchProducts().first).single;

    expect(product.onHand, 3);
    expect(product.tradeInCount, 1);
    expect(product.oldestReceivedAt, DateTime.utc(2026, 10, 1, 10));
    expect(product.isLow, isTrue);
    expect(product.isStale(DateTime.utc(2026, 12, 5)), isTrue);

    final stock = await repository.watchProductStock('p').first;
    expect(stock.total, 3);
    expect(stock.qtyOf('v2'), 1);
    expect([for (final u in stock.units) u.id], ['u1', 'u2']);
    expect(stock.units.last.isUsed, isTrue);
  });
}
