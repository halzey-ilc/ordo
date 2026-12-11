import 'dart:convert';

import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/data/sales_row_utils.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:sqlite_async/sqlite_async.dart';

/// Продажа (или обмен) как набор строк для локальной базы и документ для
/// сервера.
///
/// Все id выдаются один раз при сборке: строки на устройстве и документ
/// `sale` несут одни и те же id, поэтому повтор отправки не создаёт дубль.
final class SaleDocument {
  new _({
    required this.saleId,
    required this.location,
    required this.draft,
    required this.shiftId,
    required this.userId,
    required this.now,
    required this.currency,
    required this.customer,
    required this.lines,
    required this.tradeIn,
    required this.debt,
    required this.schedule,
    required this.payments,
    required this.exchangeId,
    required this.returned,
    required this._newId,
  });

  factory build({
    required String saleId,
    required WorkLocation location,
    required SaleDraft draft,
    required String? shiftId,
    required String? userId,
    required DateTime now,
    required String Function() newId,
  }) {
    final nowTime = now;
    final currency = draft.toPay.currency.code;

    final customer = switch (draft.customer) {
      final c? => Customer(
        id: c.id ?? newId(),
        name: c.name.trim(),
        phone: c.phone?.trim(),
      ),
      null => null,
    };

    final lines = [
      for (final line in draft.lines)
        {
          'id': newId(),
          'variant_id': line.variant.variantId,
          'serial_unit_id': ?line.unitId,
          'qty': line.qty,
          'unit_price_minor': line.unitPrice.amountMinor,
          'discount_minor': line.discount?.amountMinor ?? 0,
        },
    ];

    final tradeIn = switch (draft.tradeIn) {
      final t? => {
        'id': newId(),
        'variant_id': t.variant.variantId,
        'serial_unit_id': newId(),
        'imei': ?t.imei?.value,
        'condition': t.condition,
        'battery_pct': ?t.batteryPct,
        'valuation_minor': t.valuation.amountMinor,
      },
      null => null,
    };

    final debtAmount = draft.debtAmount;
    final terms = draft.debtTerms;
    final schedule = draft.schedule(nowTime);
    final debt = debtAmount == null || terms == null
        ? null
        : {
            'id': newId(),
            'kind': terms.installment ? 'installment' : 'debt',
            'principal_minor': debtAmount.amountMinor,
            'due_date': ?sqlDate(
              terms.installment ? schedule.lastOrNull?.dueDate : terms.dueDate,
            ),
            if (schedule.isNotEmpty)
              'schedule': [
                for (final step in schedule)
                  {
                    'seq': step.seq,
                    'due_date': sqlDate(step.dueDate),
                    'amount_minor': step.amount.amountMinor,
                  },
              ],
          };

    final payments = [
      for (final MapEntry(:key, :value) in draft.payments.entries)
        {'id': newId(), 'method': key.code, 'amount_minor': value.amountMinor},
      if (draft.tradeIn case final t?)
        {
          'id': newId(),
          'method': 'trade_in',
          'amount_minor': t.valuation.amountMinor,
        },
      if (draft.exchangeUsed case final used? when used.isPositive)
        {'id': newId(), 'method': 'exchange', 'amount_minor': used.amountMinor},
    ];

    // Обмен: возвращаемые строки старого чека, у каждой — своя новая id.
    final exchange = draft.exchange;
    final exchangeId = exchange == null ? null : newId();
    final returned = <RefundLinePick>[
      if (exchange != null)
        for (final line in exchange.sale.lines)
          if ((exchange.lines[line.id] ?? 0) > 0)
            (id: newId(), line: line, qty: exchange.lines[line.id]!),
    ];

    return SaleDocument._(
      saleId: saleId,
      location: location,
      draft: draft,
      shiftId: shiftId,
      userId: userId,
      now: nowTime.toIso8601String(),
      currency: currency,
      customer: customer,
      lines: lines,
      tradeIn: tradeIn,
      debt: debt,
      schedule: schedule,
      payments: payments,
      exchangeId: exchangeId,
      returned: returned,
      newId: newId,
    );
  }

  final String saleId;
  final WorkLocation location;
  final SaleDraft draft;
  final String? shiftId;
  final String? userId;
  final String now;
  final String currency;
  final Customer? customer;
  final List<Map<String, Object?>> lines;
  final Map<String, Object?>? tradeIn;
  final Map<String, Object?>? debt;
  final List<InstallmentStep> schedule;
  final List<Map<String, Object?>> payments;
  final String? exchangeId;
  final List<RefundLinePick> returned;
  final String Function() _newId;

  /// Пишет чек в локальную базу и кладёт документ в очередь — одной
  /// транзакцией, чтобы чек и остаток никогда не разошлись.
  Future<void> writeLocal(SqliteWriteContext tx) async {
    // Локальные копии: Dart не сужает тип публичных полей после проверки.
    final SaleDocument(:customer, :tradeIn, :debt, :exchangeId) = this;
    final exchange = draft.exchange;
    final org = location.orgId;
    // Обмен: сначала возврат — телефон и товар снова на складе.
    if (exchange != null && exchangeId != null) {
      final original = await tx.get(
        'SELECT org_id, location_id FROM sales WHERE id = ?',
        [exchange.sale.id],
      );
      await writeLocalRefund(
        tx,
        id: exchangeId,
        orgId: original['org_id']! as String,
        saleId: exchange.sale.id,
        locationId: original['location_id']! as String,
        shiftId: shiftId,
        kind: 'exchange',
        method: 'exchange',
        goods: exchange.goods,
        lines: returned,
        userId: userId,
        now: now,
        newId: _newId,
        exchangeSaleId: saleId,
        change: draft.change,
      );
    }
    if (customer != null) {
      final exists = await tx.getOptional(
        'SELECT 1 FROM contacts WHERE id = ?',
        [customer.id],
      );
      if (exists == null) {
        await tx.execute(
          'INSERT INTO contacts (id, org_id, kind, name, phone, created_at, '
          "updated_at) VALUES (?, ?, 'customer', ?, ?, ?, ?)",
          [customer.id, org, customer.name, customer.phone, now, now],
        );
      }
    }
    final total = draft.goods.amountMinor;
    await tx.execute(
      'INSERT INTO sales (id, org_id, location_id, shift_id, customer_id, '
      'seller_id, status, currency, subtotal_minor, discount_minor, '
      'total_minor, completed_at, created_at) VALUES (?, ?, ?, ?, ?, ?, '
      "'completed', ?, ?, 0, ?, ?, ?)",
      [
        saleId,
        org,
        location.id,
        shiftId,
        customer?.id,
        userId,
        currency,
        total,
        total,
        now,
        now,
      ],
    );
    for (final (i, line) in draft.lines.indexed) {
      final payload = lines[i];
      await tx.execute(
        'INSERT INTO sale_lines (id, org_id, sale_id, variant_id, '
        'serial_unit_id, qty, currency, unit_price_minor, discount_minor, '
        'total_minor, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          payload['id'],
          org,
          saleId,
          line.variant.variantId,
          line.unitId,
          line.qty,
          currency,
          line.unitPrice.amountMinor,
          line.discount?.amountMinor ?? 0,
          line.total.amountMinor,
          now,
        ],
      );
      if (line.unitId case final unitId?) {
        await tx.execute(
          "UPDATE serial_units SET status = 'sold', sold_at = ?, "
          'updated_at = ? WHERE id = ?',
          [now, now, unitId],
        );
      }
      await addLocalStock(
        tx,
        orgId: org,
        locationId: location.id,
        variantId: line.variant.variantId,
        qty: -line.qty,
        now: now,
        newId: _newId,
      );
    }
    if (draft.tradeIn case final t?) {
      final unitId = tradeIn!['serial_unit_id'];
      await tx.execute(
        'INSERT INTO serial_units (id, org_id, variant_id, location_id, '
        'imei1, condition, battery_pct, status, received_at, created_at, '
        "updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, 'in_stock', ?, ?, ?)",
        [
          unitId,
          org,
          t.variant.variantId,
          location.id,
          t.imei?.value,
          t.condition,
          t.batteryPct,
          now,
          now,
          now,
        ],
      );
      await tx.execute(
        'INSERT INTO trade_ins (id, org_id, location_id, sale_id, '
        'customer_id, variant_id, serial_unit_id, imei, condition, '
        'battery_pct, valuation_minor, currency, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          tradeIn['id'],
          org,
          location.id,
          saleId,
          customer?.id,
          t.variant.variantId,
          unitId,
          t.imei?.value,
          t.condition,
          t.batteryPct,
          t.valuation.amountMinor,
          currency,
          now,
        ],
      );
      await addLocalStock(
        tx,
        orgId: org,
        locationId: location.id,
        variantId: t.variant.variantId,
        qty: 1,
        now: now,
        newId: _newId,
      );
    }
    if (debt != null) {
      await tx.execute(
        'INSERT INTO debts (id, org_id, contact_id, sale_id, location_id, '
        'kind, status, principal_minor, currency, due_date, created_at) '
        "VALUES (?, ?, ?, ?, ?, ?, 'open', ?, ?, ?, ?)",
        [
          debt['id'],
          org,
          customer?.id,
          saleId,
          location.id,
          debt['kind'],
          debt['principal_minor'],
          currency,
          debt['due_date'],
          now,
        ],
      );
      for (final step in schedule) {
        await tx.execute(
          'INSERT INTO installment_schedule (id, org_id, debt_id, seq, '
          'due_date, amount_minor, paid_minor) VALUES (?, ?, ?, ?, ?, ?, 0)',
          [
            _newId(),
            org,
            debt['id'],
            step.seq,
            sqlDate(step.dueDate),
            step.amount.amountMinor,
          ],
        );
      }
    }
    for (final pay in payments) {
      final method = pay['method'];
      await tx.execute(
        'INSERT INTO payments (id, org_id, sale_id, method, amount_minor, '
        'currency, debt_id, trade_in_id, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          pay['id'],
          org,
          saleId,
          method,
          pay['amount_minor'],
          currency,
          if (method == 'debt') debt?['id'] else null,
          if (method == 'trade_in') tradeIn?['id'] else null,
          now,
        ],
      );
    }
    final salePayload = {
      'id': saleId,
      'location_id': location.id,
      'shift_id': ?shiftId,
      'completed_at': now,
      'currency': currency,
      if (customer != null)
        'customer': {
          'id': customer.id,
          'name': customer.name,
          'phone': ?customer.phone,
        },
      'lines': lines,
      'trade_in': ?tradeIn,
      'debt': ?debt,
      'payments': payments,
    };
    if (exchange != null && exchangeId != null) {
      final change = draft.change;
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) '
        "VALUES (?, 'exchange', ?)",
        [
          exchangeId,
          jsonEncode({
            'id': exchangeId,
            'sale_id': exchange.sale.id,
            'shift_id': ?shiftId,
            'lines': [
              for (final r in returned)
                {'id': r.id, 'sale_line_id': r.line.id, 'qty': r.qty},
            ],
            if (change != null && change.isPositive) 'change_method': 'cash',
            'sale': salePayload,
          }),
        ],
      );
    } else {
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) '
        "VALUES (?, 'sale', ?)",
        [saleId, jsonEncode(salePayload)],
      );
    }
  }
}
