import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/catalog/data/powersync_catalog_repository.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _org = '20000000-0000-0000-0000-000000000001';
const _user = '10000000-0000-0000-0000-000000000001';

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
  Future<void> addMembership() async {
    await db.execute(
      'INSERT INTO memberships (id, org_id, user_id, role, is_active) '
      "VALUES ('m1', ?, ?, 'owner', 1)",
      [_org, _user],
    );
    await (await db.getNextCrudTransaction())!.complete();
  }

  NewProduct product(String name, int som) => NewProduct.create(
    name: name,
    tracking: ProductTracking.quantity,
    price: Money.major(som, Currency.kgs),
  ).valueOrNull!;

  test('без организации на устройстве товар не создаётся', () async {
    final result = await repository.addProduct(product('Чехол', 900));

    expect(result.failureOrNull, isA<CatalogNoOrganization>());
    expect(await db.getAll('SELECT * FROM products'), isEmpty);
  });

  test('товар и вариант уходят в очередь одной транзакцией', () async {
    await addMembership();

    final result = await repository.addProduct(product('Чехол', 900));

    expect(result.valueOrNull, 'id-1');
    final tx = (await db.getNextCrudTransaction())!;
    expect(tx.crud.map((e) => '${e.op.toJson()} ${e.table}/${e.id}'), [
      'PUT products/id-1',
      'PUT product_variants/id-2',
    ]);
    expect(tx.crud.first.opData, containsPair('org_id', _org));
    expect(tx.crud.last.opData, {
      'org_id': _org,
      'product_id': 'id-1',
      'name': '',
      'price_currency': 'KGS',
      'sale_price_minor': 90000,
      'min_price_minor': 0,
      'created_at': '2026-12-05T10:00:00.000Z',
      'updated_at': '2026-12-05T10:00:00.000Z',
    });
    // jsonb attributes не отправляем: сервер подставит объект по умолчанию.
    expect(jsonEncode(tx.crud.first.opData), isNot(contains('attributes')));
  });

  test('список обновляется сразу после добавления, без сети', () async {
    await addMembership();
    final updates = repository.watchProducts();
    final expectation = expectLater(
      updates,
      emitsThrough([
        const CatalogProduct(
          id: 'id-1',
          name: 'Чехол',
          tracking: ProductTracking.quantity,
          variantCount: 1,
          minPrice: Money(90000, Currency.kgs),
        ),
      ]),
    );

    await repository.addProduct(product('Чехол', 900));
    await expectation;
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
}
