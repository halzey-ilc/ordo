import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncSaleRepository repository;
  final from = DateTime.utc(2026, 12, 2);

  Future<void> insert(String table, Map<String, Object?> row) => db.execute(
    'INSERT INTO $table (${row.keys.join(', ')}) '
    'VALUES (${List.filled(row.length, '?').join(', ')})',
    row.values.toList(),
  );

  Future<void> sale(
    String id,
    String seller,
    String at,
    List<(String variant, int qty, int minor)> lines, {
    String status = 'completed',
  }) async {
    final total = lines.fold(0, (sum, l) => sum + l.$3);
    await insert('sales', {
      'id': id,
      'seller_id': seller,
      'status': status,
      'total_minor': total,
      'completed_at': at,
    });
    for (final (i, l) in lines.indexed) {
      await insert('sale_lines', {
        'id': '$id-$i',
        'sale_id': id,
        'variant_id': l.$1,
        'qty': l.$2,
        'total_minor': l.$3,
      });
    }
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_leaders_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    repository = PowerSyncSaleRepository(
      db: db,
      currentUserId: () => 'u1',
      seesCosts: () => Stream.value(true),
    );
    await insert('products', {'id': 'p1', 'name': 'iPhone 15'});
    await insert('products', {'id': 'p2', 'name': 'Чехол'});
    await insert('product_variants', {
      'id': 'v1',
      'product_id': 'p1',
      'name': '128 ГБ',
    });
    await insert('product_variants', {
      'id': 'v2',
      'product_id': 'p2',
      'name': '',
    });
    await insert('profiles', {'id': 's1', 'full_name': 'Айбек'});
    await insert('profiles', {'id': 's2', 'full_name': 'Нурлан'});
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test(
    'товары и продавцы по выручке, чек с двумя строками — один чек',
    () async {
      await sale('a', 's1', '2026-12-03T10:00:00Z', [
        ('v1', 1, 8000000),
        ('v2', 2, 100000),
      ]);
      await sale('b', 's2', '2026-12-04 12:00:00Z', [('v1', 1, 7900000)]);
      await sale('c', 's2', '2026-12-05T12:00:00Z', [('v2', 3, 150000)]);

      final leaders = await repository.watchLeaders(from: from).first;

      expect(leaders.products.map((p) => p.name), [
        'iPhone 15 128 ГБ',
        'Чехол',
      ]);
      expect(leaders.products.first.qty, 2);
      expect(leaders.products.first.revenue.amountMinor, 15900000);
      expect(leaders.products.last.qty, 5);

      expect(leaders.sellers.map((s) => s.name), ['Айбек', 'Нурлан']);
      expect(leaders.sellers.first.checks, 1);
      expect(leaders.sellers.first.revenue.amountMinor, 8100000);
      expect(leaders.sellers.last.checks, 2);
    },
  );

  test('отменённые чеки и чеки до начала периода не считаются', () async {
    await sale('a', 's1', '2026-12-01T23:00:00Z', [('v1', 1, 8000000)]);
    await sale('b', 's1', '2026-12-03T10:00:00Z', [
      ('v1', 1, 8000000),
    ], status: 'cancelled');
    await sale('c', 's2', '2026-12-03T10:00:00Z', [('v2', 1, 50000)]);

    final leaders = await repository.watchLeaders(from: from).first;

    expect(leaders.products.single.name, 'Чехол');
    expect(leaders.sellers.single.name, 'Нурлан');
  });

  test('отмены продавца считаются по возвратам периода', () async {
    await sale('a', 's2', '2026-12-03T10:00:00Z', [('v1', 1, 8000000)]);
    for (final (i, at) in [
      '2026-12-03T11:00:00Z',
      '2026-12-04T11:00:00Z',
      '2026-11-20T11:00:00Z',
    ].indexed) {
      await insert('refunds', {
        'id': 'r$i',
        'sale_id': 'a',
        'created_by': 's2',
        'created_at': at,
      });
    }

    final leaders = await repository.watchLeaders(from: from).first;

    expect(leaders.sellers.single.refunds, 2);
  });

  test('не больше limit строк', () async {
    for (var i = 0; i < 4; i++) {
      await sale('s$i', 's1', '2026-12-03T10:00:00Z', [('v1', 1, 100 + i)]);
    }
    await sale('x', 's2', '2026-12-03T10:00:00Z', [('v2', 1, 50)]);

    final leaders = await repository.watchLeaders(from: from, limit: 1).first;

    expect(leaders.products.single.name, 'iPhone 15 128 ГБ');
    expect(leaders.sellers.single.name, 'Айбек');
  });
}
