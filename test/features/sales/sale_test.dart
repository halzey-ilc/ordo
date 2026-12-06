import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _org = 'org-1';
const _user = 'user-1';

Money _som(int v) => Money.major(v, Currency.kgs);

final _phone = StockVariant(
  variantId: 'v1',
  productId: 'p1',
  productName: 'iPhone 15',
  variantName: '128 ГБ',
  isSerial: true,
  salePrice: _som(67990),
  minPrice: _som(65000),
);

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
  group('скидка процентом', () {
    test('розница минус процент, до целых сомов', () {
      final line = CartLine(variant: _case, unitPrice: _som(900), qty: 3);
      final (next, clamped) = line.withPercentDiscount(
        15,
        canGoBelowMin: false,
      );
      // 900 − 15 % = 765 за штуку.
      expect(next.total, _som(2295));
      expect(clamped, isFalse);
      expect(
        next.withPercentDiscount(0, canGoBelowMin: false).$1.discount,
        isNull,
      );
    });

    test('без права — не ниже минимальной', () {
      final line = CartLine(variant: _phone, unitPrice: _som(67990));
      final (seller, clamped) = line.withPercentDiscount(
        10,
        canGoBelowMin: false,
      );
      expect(seller.total, _som(65000));
      expect(clamped, isTrue);
      final (owner, _) = line.withPercentDiscount(10, canGoBelowMin: true);
      // 67 990 − 6 799 = 61 191.
      expect(owner.total, _som(61191));
    });
  });

  group('SaleDraft', () {
    test('оплата должна сходиться до тыйына', () {
      final lines = [CartLine(variant: _case, unitPrice: _som(900), qty: 2)];
      final short = SaleDraft.create(
        lines: lines,
        payments: {PaymentMethod.cash: _som(1000)},
        allowBelowMin: false,
      );
      expect(short.failureOrNull, isA<PaymentsMismatch>());
      expect((short.failureOrNull! as PaymentsMismatch).difference, _som(800));
      final ok = SaleDraft.create(
        lines: lines,
        payments: {
          PaymentMethod.cash: _som(1000),
          PaymentMethod.mbank: _som(800),
        },
        allowBelowMin: false,
      );
      expect(ok.isOk, isTrue);
    });

    test('ниже минимальной цены продавцу нельзя, владельцу можно', () {
      final lines = [
        CartLine(variant: _case, unitPrice: _som(900), discount: _som(500)),
      ];
      final payments = {PaymentMethod.cash: _som(400)};
      expect(
        SaleDraft.create(
          lines: lines,
          payments: payments,
          allowBelowMin: false,
        ).failureOrNull,
        isA<PriceBelowMin>(),
      );
      expect(
        SaleDraft.create(
          lines: lines,
          payments: payments,
          allowBelowMin: true,
        ).isOk,
        isTrue,
      );
    });

    test('долг без покупателя не проводится', () {
      final result = SaleDraft.create(
        lines: [CartLine(variant: _case, unitPrice: _som(900))],
        payments: {PaymentMethod.debt: _som(900)},
        allowBelowMin: false,
      );
      expect(result.failureOrNull, isA<DebtNeedsCustomer>());
    });

    test('график рассрочки: остаток в последнем платеже', () {
      final draft = SaleDraft.create(
        lines: [CartLine(variant: _case, unitPrice: _som(1000))],
        payments: {PaymentMethod.debt: _som(1000)},
        allowBelowMin: false,
        customer: const Customer(name: 'Айбек'),
        debtTerms: const DebtTerms(installment: true, months: 3),
      ).valueOrNull!;
      final steps = draft.schedule(DateTime.utc(2026, 12, 5));
      expect(steps.map((s) => s.amount.amountMinor), [33333, 33333, 33334]);
      expect(steps.first.dueDate, DateTime.utc(2027, 1, 5));
    });

    test('trade-in уменьшает сумму к оплате', () {
      final draft = SaleDraft.create(
        lines: [
          CartLine(variant: _phone, unitPrice: _som(67990), unitId: 'u1'),
        ],
        payments: {PaymentMethod.cash: _som(45990)},
        allowBelowMin: false,
        tradeIn: TradeIn(variant: _phone, valuation: _som(22000)),
      );
      expect(draft.valueOrNull?.toPay, _som(45990));
    });
  });

  group('PowerSyncSaleRepository', () {
    late Directory dir;
    late PowerSyncDatabase db;
    late PowerSyncSaleRepository repository;
    var ids = 0;
    const location = WorkLocation(id: 'l1', orgId: _org, name: 'ЦУМ');

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('ordo_sale_');
      db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
      await db.initialize();
      ids = 0;
      repository = PowerSyncSaleRepository(
        db: db,
        currentUserId: () => _user,
        seesCosts: () => Stream.value(true),
        newId: () => 'id-${++ids}',
        clock: () => DateTime.utc(2026, 12, 5, 10),
      );
      await db.writeTransaction((tx) async {
        await tx.execute(
          'INSERT INTO serial_units (id, org_id, variant_id, location_id, '
          "imei1, status, received_at) VALUES ('u1', ?, 'v1', 'l1', "
          "'490154203237518', 'in_stock', '2026-12-01T00:00:00Z')",
          [_org],
        );
        await tx.execute(
          'INSERT INTO stock_balances (id, org_id, location_id, variant_id, '
          "qty) VALUES ('b1', ?, 'l1', 'v1', 1), ('b2', ?, 'l1', 'v2', 5)",
          [_org, _org],
        );
      });
      for (
        var tx = await db.getNextCrudTransaction();
        tx != null;
        tx = await db.getNextCrudTransaction()
      ) {
        await tx.complete();
      }
    });

    tearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });

    Future<int> qty(String variant) async =>
        (await db.get('SELECT qty FROM stock_balances WHERE variant_id = ?', [
              variant,
            ]))['qty']!
            as int;

    test('продажа: остатки сразу, на сервер — один документ', () async {
      final draft = SaleDraft.create(
        lines: [
          CartLine(
            variant: _phone,
            unitPrice: _som(67990),
            unitId: 'u1',
            imei: '490154203237518',
          ),
          CartLine(variant: _case, unitPrice: _som(900), qty: 2),
        ],
        payments: {
          PaymentMethod.cash: _som(30000),
          PaymentMethod.debt: _som(17790),
        },
        allowBelowMin: false,
        tradeIn: TradeIn(variant: _phone, valuation: _som(22000)),
        customer: const Customer(name: 'Нурлан', phone: '0555123456'),
        debtTerms: const DebtTerms(installment: true, months: 3),
      ).valueOrNull!;

      final result = await repository.completeSale(location, draft);
      expect(result.isOk, isTrue);

      // Продали один телефон и приняли один в trade-in.
      expect(await qty('v1'), 1);
      expect(await qty('v2'), 3);
      final sold = await db.get(
        "SELECT status FROM serial_units WHERE id = 'u1'",
      );
      expect(sold['status'], 'sold');
      final debts = await repository.watchDebts().first;
      expect(debts.single.customerName, 'Нурлан');
      expect(debts.single.rest, _som(17790));
      expect(debts.single.totalSteps, 3);

      final tx = (await db.getNextCrudTransaction())!;
      final doc = tx.crud.singleWhere((e) => e.table == documentOutboxTable);
      expect(doc.opData!['kind'], 'sale');
      final payload =
          jsonDecode(doc.opData!['payload']! as String) as Map<String, Object?>;
      final payments = (payload['payments']! as List)
          .cast<Map<String, Object?>>();
      final paid = payments.fold<int>(
        0,
        (sum, p) => sum + (p['amount_minor']! as int),
      );
      // Сервер проверяет: оплаты (с trade-in) равны сумме строк.
      expect(paid, 6799000 + 180000);
      expect(payments.map((p) => p['method']), contains('trade_in'));
      expect((payload['debt']! as Map)['kind'], 'installment');
      expect((payload['debt']! as Map)['schedule']! as List, hasLength(3));
      expect((payload['customer']! as Map)['name'], 'Нурлан');
    });

    test('проданный телефон второй раз не продаётся', () async {
      final draft = SaleDraft.create(
        lines: [
          CartLine(variant: _phone, unitPrice: _som(67990), unitId: 'u1'),
        ],
        payments: {PaymentMethod.cash: _som(67990)},
        allowBelowMin: false,
      ).valueOrNull!;
      expect((await repository.completeSale(location, draft)).isOk, isTrue);
      expect(
        (await repository.completeSale(location, draft)).failureOrNull,
        isA<UnitNotAvailable>(),
      );
    });

    test('платёж по долгу закрывает долг и уходит документом', () async {
      final draft = SaleDraft.create(
        lines: [CartLine(variant: _case, unitPrice: _som(900))],
        payments: {PaymentMethod.debt: _som(900)},
        allowBelowMin: false,
        customer: const Customer(name: 'Айгуль'),
      ).valueOrNull!;
      await repository.completeSale(location, draft);
      final debt = (await repository.watchDebts().first).single;

      expect(
        (await repository.payDebt(
          debt.id,
          PaymentMethod.cash,
          _som(1000),
        )).failureOrNull,
        isA<DebtPaymentInvalid>(),
      );
      expect(
        (await repository.payDebt(debt.id, PaymentMethod.cash, _som(900))).isOk,
        isTrue,
      );
      expect(await repository.watchDebts().first, isEmpty);
    });

    test('итоги дня: выручка, чеки, прибыль из себестоимости', () async {
      final draft = SaleDraft.create(
        lines: [CartLine(variant: _case, unitPrice: _som(900), qty: 2)],
        payments: {PaymentMethod.cash: _som(1800)},
        allowBelowMin: false,
      ).valueOrNull!;
      await repository.completeSale(location, draft);
      final line = await db.get('SELECT id FROM sale_lines LIMIT 1');
      await db.execute(
        'INSERT INTO sale_line_costs (id, org_id, unit_cost_minor, currency) '
        "VALUES (?, ?, 40000, 'KGS')",
        [line['id'], _org],
      );

      final stats = await repository
          .watchStats(from: DateTime.utc(2026, 12, 5), days: 1)
          .first;
      expect(stats.revenue, _som(1800));
      expect(stats.checks, 1);
      expect(stats.profit, _som(1000));
      expect(stats.averageCheck, _som(1800));
    });
  });
}
