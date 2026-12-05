import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _org = 'org-1';
Money _som(int v) => Money.major(v, Currency.kgs);

final _case = StockVariant(
  variantId: 'v2',
  productId: 'p2',
  productName: 'Чехол',
  variantName: '',
  isSerial: false,
  salePrice: _som(900),
  minPrice: _som(500),
);

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncShiftRepository shifts;
  late PowerSyncSaleRepository sales;
  var ids = 0;
  const location = WorkLocation(id: 'l1', orgId: _org, name: 'ЦУМ');

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_shift_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    ids = 0;
    String newId() => 'id-${++ids}';
    DateTime clock() => DateTime.utc(2026, 12, 5, 10);
    shifts = PowerSyncShiftRepository(
      db: db,
      currentUserId: () => 'u1',
      newId: newId,
      clock: clock,
    );
    sales = PowerSyncSaleRepository(
      db: db,
      currentUserId: () => 'u1',
      seesCosts: () => Stream.value(false),
      newId: newId,
      clock: clock,
    );
    await db.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p2', ?, 'Чехол', 'quantity')",
      [_org],
    );
    await db.execute(
      'INSERT INTO product_variants (id, org_id, product_id, name) '
      "VALUES ('v2', ?, 'p2', '')",
      [_org],
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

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

  test('смена: продажа, возврат, расход и сверка наличных', () async {
    expect((await shifts.openShift(location, _som(5000))).isOk, isTrue);
    expect(
      (await shifts.openShift(location, _som(1))).failureOrNull,
      isA<ShiftAlreadyOpen>(),
    );
    final shift = (await shifts.watchOpenShift('l1').first)!;

    final draft = SaleDraft.create(
      lines: [CartLine(variant: _case, unitPrice: _som(900), qty: 2)],
      payments: {PaymentMethod.cash: _som(1800)},
      allowBelowMin: false,
    ).valueOrNull!;
    await sales.completeSale(location, draft);

    final sale =
        (await shifts.watchSales(from: DateTime.utc(2026, 12, 5)).first).single;
    final line = sale.lines.single;
    expect(
      (await shifts.refund(sale, {
        line.id: 3,
      }, PaymentMethod.cash)).failureOrNull,
      isA<RefundTooMany>(),
    );
    expect(
      (await shifts.refund(sale, {line.id: 1}, PaymentMethod.cash)).valueOrNull,
      _som(900),
    );
    await shifts.addExpense(location, ExpenseCategory.taxi, _som(200));

    final summary = await shifts.watchSummary(shift).first;
    expect(summary.checks, 1);
    expect(summary.expectedCash, _som(5700));

    final closed = await shifts.closeShift(shift, _som(5600));
    expect(closed.valueOrNull, _som(5700));
    expect(await shifts.watchOpenShift('l1').first, isNull);

    final again =
        (await shifts.watchSales(from: DateTime.utc(2026, 12, 5)).first).single;
    expect(again.lines.single.refundableQty, 1);
    expect(again.refunded, _som(900));

    final docs = await documents();
    expect(docs.map((d) => d['kind']), [
      'shift_open',
      'sale',
      'refund',
      'expense',
      'shift_close',
    ]);
    expect(docs[1]['shift_id'], shift.id);
    expect(docs[2]['shift_id'], shift.id);
    expect(docs[4]['counted_cash_minor'], 560000);
  });
}
