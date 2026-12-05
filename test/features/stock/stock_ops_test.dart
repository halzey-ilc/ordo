import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/data/powersync_stock_ops_repository.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _org = 'org-1';
const _cum = WorkLocation(id: 'l1', orgId: _org, name: 'ЦУМ');
const _bishkek = WorkLocation(id: 'l2', orgId: _org, name: 'Old Bishkek');
const _imei = '352099001761481';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncStockOpsRepository repo;
  var ids = 0;

  Future<void> seed({required String role}) async {
    final rows = <(String, List<Object?>)>[
      (
        'INSERT INTO memberships (id, org_id, user_id, role, is_active) '
            'VALUES (?, ?, ?, ?, 1)',
        ['m1', _org, 'u1', role],
      ),
      // Продавец работает в обеих точках: отправляет и принимает.
      for (final l in [_cum, _bishkek])
        (
          'INSERT INTO membership_locations (id, org_id, membership_id, '
              'location_id) VALUES (?, ?, ?, ?)',
          ['ml-${l.id}', _org, 'm1', l.id],
        ),
      for (final l in [_cum, _bishkek])
        (
          'INSERT INTO locations (id, org_id, name, is_active) '
              'VALUES (?, ?, ?, 1)',
          [l.id, _org, l.name],
        ),
      (
        'INSERT INTO products (id, org_id, name, tracking) VALUES '
            "('p1', ?, 'iPhone 15', 'serial'), ('p2', ?, 'Чехол', 'quantity')",
        [_org, _org],
      ),
      (
        'INSERT INTO product_variants (id, org_id, product_id, name, '
            'barcode, sale_price_minor, price_currency) VALUES '
            "('v1', ?, 'p1', '128', NULL, 6799000, 'KGS'), "
            "('v2', ?, 'p2', '', '4600000000017', 90000, 'KGS')",
        [_org, _org],
      ),
      (
        'INSERT INTO serial_units (id, org_id, variant_id, location_id, '
            "imei1, status, received_at) VALUES ('s1', ?, 'v1', 'l1', ?, "
            "'in_stock', '2026-12-01T00:00:00Z')",
        [_org, _imei],
      ),
      (
        'INSERT INTO stock_balances (id, org_id, location_id, variant_id, '
            "qty) VALUES ('b1', ?, 'l1', 'v1', 1), ('b2', ?, 'l1', 'v2', 10)",
        [_org, _org],
      ),
    ];
    for (final (sql, args) in rows) {
      await db.execute(sql, args);
    }
  }

  Future<int> qty(String location, String variant) async {
    final row = await db.get(
      'SELECT coalesce(sum(qty), 0) AS n FROM stock_balances '
      'WHERE location_id = ? AND variant_id = ?',
      [location, variant],
    );
    return row['n']! as int;
  }

  Future<String?> unitStatus() async =>
      (await db.get(
            "SELECT status FROM serial_units WHERE id = 's1'",
          ))['status']
          as String?;

  Future<List<Map<String, Object?>>> documents() async {
    final result = <Map<String, Object?>>[];
    for (
      var tx = await db.getNextCrudTransaction();
      tx != null;
      tx = await db.getNextCrudTransaction()
    ) {
      for (final e in tx.crud) {
        if (e.table == documentOutboxTable) {
          result.add({
            'kind': e.opData!['kind'],
            ...jsonDecode(e.opData!['payload']! as String)
                as Map<String, Object?>,
          });
        }
      }
      await tx.complete();
    }
    return result;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_ops_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    ids = 0;
    repo = PowerSyncStockOpsRepository(
      db: db,
      currentUserId: () => 'u1',
      newId: () => 'id-${++ids}',
      clock: () => DateTime.utc(2026, 12, 5, 10),
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('перемещение: уходит сразу, приходит после приёмки', () async {
    await seed(role: 'seller');
    final phone = (await repo.itemByCode('l1', _imei))!.valueOrNull!;
    final cases = (await repo.itemByCode(
      'l1',
      '4600000000017',
    ))!.valueOrNull!.withQty(3);

    expect(
      (await repo.sendTransfer(_cum, _cum, [phone])).failureOrNull,
      isA<OpsSameLocation>(),
    );
    expect(
      (await repo.sendTransfer(_cum, _bishkek, [phone, cases])).isOk,
      true,
    );
    expect(await qty('l1', 'v2'), 7);
    expect(await unitStatus(), 'in_transfer');
    expect(
      (await repo.itemByCode('l1', _imei))!.failureOrNull,
      isA<OpsUnitNotHere>(),
    );

    final incoming = await repo.watchIncoming().first;
    expect(incoming.single.count, 4);
    await repo.receiveTransfer(incoming.single);
    expect(await qty('l2', 'v2'), 3);
    expect(await qty('l2', 'v1'), 1);
    expect(await repo.watchIncoming().first, isEmpty);

    final docs = await documents();
    expect(docs.map((d) => d['kind']), ['transfer', 'transfer_receive']);
    expect((docs.first['lines']! as List).length, 2);
  });

  test('списание и ревизия — только владельцу и администратору', () async {
    await seed(role: 'seller');
    final phone = (await repo.itemByCode('l1', _imei))!.valueOrNull!;
    expect(
      (await repo.writeOff(_cum, WriteOffReason.damaged, [
        phone,
      ])).failureOrNull,
      isA<OpsNotAllowed>(),
    );
    expect(
      (await repo.postCount(_cum, const [])).failureOrNull,
      isA<OpsNotAllowed>(),
    );
  });

  test('списание телефона', () async {
    await seed(role: 'owner');
    final phone = (await repo.itemByCode('l1', _imei))!.valueOrNull!;
    expect(
      (await repo.writeOff(_cum, WriteOffReason.damaged, [phone])).isOk,
      true,
    );
    expect(await unitStatus(), 'written_off');
    expect(await qty('l1', 'v1'), 0);
    final doc = (await documents()).single;
    expect(doc['kind'], 'write_off');
    expect(doc['reason'], 'damaged');
  });

  test('ревизия: недостача в штуках и сомах, остатки выровнены', () async {
    await seed(role: 'owner');
    final sheet = await repo.countSheet('l1');
    expect(sheet.map((i) => (i.key, i.expected)), [('s1', 1), ('v2', 10)]);

    // Телефона нет на полке, чехлов 8 вместо 10.
    final counted = [sheet[0], sheet[1].withCounted(8)];
    final result = CountResult.fromItems(counted, Currency.kgs);
    expect(result.shortageQty, 3);
    expect(result.shortage, const Money(6799000 + 2 * 90000, Currency.kgs));
    expect(result.surplusQty, 0);

    expect((await repo.postCount(_cum, counted)).isOk, true);
    expect(await qty('l1', 'v2'), 8);
    expect(await unitStatus(), 'written_off');
    final doc = (await documents()).single;
    expect(doc['kind'], 'inventory');
    expect((doc['lines']! as List).length, 2);
  });
}
