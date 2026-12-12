import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/money_flow_query.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

Money _som(int v) => Money.major(v, Currency.kgs);

void main() {
  late Directory dir;
  late PowerSyncDatabase db;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_flow_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    Future<void> sale(String id, String at, List<(String, int)> paid) async {
      await db.execute(
        'INSERT INTO sales (id, org_id, location_id, status, completed_at) '
        "VALUES (?, 'o', 'l1', 'completed', ?)",
        [id, at],
      );
      for (final (method, amount) in paid) {
        await db.execute(
          'INSERT INTO payments (id, org_id, sale_id, method, amount_minor) '
          "VALUES (uuid(), 'o', ?, ?, ?)",
          [id, method, amount * 100],
        );
      }
    }

    await sale('s1', '2026-12-12 05:00:00Z', [
      ('cash', 1000),
      ('mbank', 4000),
      // Долг и trade-in — не живые деньги.
      ('debt', 9000),
      ('trade_in', 7000),
    ]);
    await sale('s0', '2026-12-10T05:00:00.000Z', [('cash', 500)]);
    await db.execute(
      'INSERT INTO debts (id, org_id, location_id, contact_id, status, '
      "principal_minor, currency) VALUES ('d', 'o', 'l1', 'c', 'closed', "
      "900000, 'KGS')",
    );
    await db.execute(
      'INSERT INTO debt_payments (id, org_id, debt_id, method, amount_minor, '
      "paid_at) VALUES ('p', 'o', 'd', 'mbank', 200000, "
      "'2026-12-12T06:00:00.000Z')",
    );
    await db.execute(
      'INSERT INTO refunds (id, org_id, sale_id, location_id, method, '
      'amount_minor, change_method, change_minor, created_at) VALUES '
      "('r', 'o', 's1', 'l1', 'cash', 30000, 'mbank', 10000, "
      "'2026-12-12T07:00:00.000Z')",
    );
    await db.execute(
      'INSERT INTO expenses (id, org_id, location_id, category, amount_minor, '
      "spent_at) VALUES ('e', 'o', 'l1', 'taxi', 20000, "
      "'2026-12-12T08:00:00.000Z')",
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<MoneyFlow> flow(int fromDay, {String? location}) => watchMoneyFlow(
    db,
    from: DateTime.utc(2026, 12, fromDay),
    to: DateTime.utc(2026, 12, 13),
    locationId: location,
  ).first;

  test('день: приход и расход по счетам, долг и обмен не считаются', () async {
    final day = await flow(12);
    expect(day.income, _som(1000 + 4000 + 2000));
    expect(day.outcome, _som(300 + 100 + 200));
    expect(day.net, _som(6400));
    expect(day.netBy(PaymentMethod.cash), _som(1000 - 300 - 200));
    expect(day.netBy(PaymentMethod.mbank), _som(6000 - 100));
    // Сумма счетов равна итогу: ничего не потерялось.
    expect(
      Money.sum(PaymentMethod.values.map(day.netBy), Currency.kgs),
      day.net,
    );
    expect(day.moves.first.kind, FlowKind.expense, reason: 'новые сверху');
  });

  test('период и точка', () async {
    expect((await flow(10)).income, _som(7500));
    expect((await flow(12, location: 'l2')).moves, isEmpty);
  });
}
