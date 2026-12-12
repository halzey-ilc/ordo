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

    final closed = await shifts.closeShift(
      shift,
      _som(5600),
      reason: CloseReason.expense,
      note: ' такси ',
    );
    expect(closed.valueOrNull, _som(5700));
    expect(await shifts.watchOpenShift('l1').first, isNull);
    final since = DateTime.utc(2026, 12, 4);
    expect(await shifts.watchLastCheck('l1', since).first, isFalse);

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
    expect(docs[4]['reason'], 'expense');
    expect(docs[4]['note'], 'такси');
  });

  test(
    'возврат чека в долг: сначала гасится долг, деньгами — остаток',
    () async {
      // Три чехла по 900: 900 наличными, 1 800 в долг.
      final draft = SaleDraft.create(
        lines: [CartLine(variant: _case, unitPrice: _som(900), qty: 3)],
        payments: {
          PaymentMethod.cash: _som(900),
          PaymentMethod.debt: _som(1800),
        },
        allowBelowMin: false,
        customer: const Customer(name: 'Айбек'),
      ).valueOrNull!;
      expect((await sales.completeSale(location, draft)).isOk, isTrue);

      var sale =
          (await shifts.watchSales(from: DateTime.utc(2026, 12, 5)).first)
              .single;
      expect(sale.debtLeft, _som(1800));
      final line = sale.lines.single;

      // Вернул один чехол: денег не выдаём, долг уменьшается.
      expect(
        (await shifts.refund(sale, {
          line.id: 1,
        }, PaymentMethod.cash)).valueOrNull,
        const Money.zero(Currency.kgs),
      );
      sale = (await shifts.watchSales(from: DateTime.utc(2026, 12, 5)).first)
          .single;
      expect(sale.debtLeft, _som(900));
      expect(sale.refunded, _som(900));
      expect((await sales.watchDebts().first).single.paid, _som(900));

      // Вернул остальные: 900 закрывают долг, 900 выдаём наличными.
      expect(
        (await shifts.refund(sale, {
          line.id: 2,
        }, PaymentMethod.cash)).valueOrNull,
        _som(900),
      );
      expect(await sales.watchDebts().first, isEmpty);
    },
  );

  test('возврат по одной штуке: последняя забирает остаток', () {
    const line = SaleLineRecord(
      id: 'l',
      title: 'Чехол',
      qty: 3,
      refundedQty: 2,
      refundedAmount: Money(6666, Currency.kgs),
      total: Money(10000, Currency.kgs),
    );
    expect(line.refundFor(1), const Money(3334, Currency.kgs));
  });

  test('обмен: зачёт, сдача наличными, один документ', () async {
    await shifts.openShift(location, _som(5000));
    final shift = (await shifts.watchOpenShift('l1').first)!;
    await sales.completeSale(
      location,
      SaleDraft.create(
        lines: [CartLine(variant: _case, unitPrice: _som(900), qty: 2)],
        payments: {PaymentMethod.cash: _som(1800)},
        allowBelowMin: false,
      ).valueOrNull!,
    );
    final sale =
        (await shifts.watchSales(from: DateTime.utc(2026, 12, 5)).first).single;
    final exchange = ExchangeReturn(
      sale: sale,
      lines: {sale.lines.single.id: 1},
    );
    expect(exchange.credit, _som(900));

    // Меняют один чехол на один по 600: зачёт 600, сдача 300.
    final draft = SaleDraft.create(
      lines: [CartLine(variant: _case, unitPrice: _som(600))],
      payments: const {},
      allowBelowMin: true,
      exchange: exchange,
    ).valueOrNull!;
    expect(draft.toPay, const Money.zero(Currency.kgs));
    expect(draft.change, _som(300));
    expect((await sales.completeSale(location, draft)).isOk, isTrue);

    final summary = await shifts.watchSummary(shift).first;
    // 5000 + 1800 продажа − 300 сдача.
    expect(summary.expectedCash, _som(6500));
    final docs = await documents();
    expect(docs.map((d) => d['kind']), ['shift_open', 'sale', 'exchange']);
    final doc = docs.last;
    expect(doc['sale_id'], sale.id);
    expect(doc['change_method'], 'cash');
    final payments = (doc['sale']! as Map)['payments']! as List;
    expect(payments.single, containsPair('method', 'exchange'));
    expect(payments.single, containsPair('amount_minor', 60000));
    final again =
        (await shifts.watchSales(from: DateTime.utc(2026, 12, 5)).first)
            .firstWhere((s) => s.id == sale.id);
    expect(again.lines.single.refundableQty, 1);
  });

  test('обмен на дороже: зачёт и доплата', () async {
    final sale = SaleRecord(
      id: 's0',
      completedAt: DateTime.utc(2026, 12, 5),
      total: _som(900),
      refunded: const Money.zero(Currency.kgs),
      payments: const {},
      lines: [
        SaleLineRecord(
          id: 'l0',
          title: 'Чехол',
          qty: 1,
          refundedQty: 0,
          total: _som(900),
        ),
      ],
    );
    final draft = SaleDraft.create(
      lines: [CartLine(variant: _case, unitPrice: _som(900), qty: 2)],
      payments: {PaymentMethod.cash: _som(900)},
      allowBelowMin: false,
      exchange: ExchangeReturn(sale: sale, lines: const {'l0': 1}),
    );
    expect(draft.valueOrNull?.exchangeUsed, _som(900));
    expect(draft.valueOrNull?.change, const Money.zero(Currency.kgs));
  });
  test('касса сошлась: причина не сохраняется', () async {
    await shifts.openShift(location, _som(5000));
    final shift = (await shifts.watchOpenShift('l1').first)!;

    final since = DateTime.utc(2026, 12, 4);
    expect(await shifts.watchLastCheck('l1', since).first, isNull);
    await shifts.closeShift(
      shift,
      _som(5000),
      reason: CloseReason.unknown,
      note: 'лишнее',
    );

    expect(await shifts.watchLastCheck('l1', since).first, isTrue);
    final doc = (await documents()).last;
    expect(doc['kind'], 'shift_close');
    expect(doc.containsKey('reason'), isFalse);
    expect(doc.containsKey('note'), isFalse);
  });
}
