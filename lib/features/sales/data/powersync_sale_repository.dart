import 'dart:convert';

import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/data/sales_leaders_mapper.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';

/// Касса и долги в локальной базе PowerSync.
///
/// Продажа пишется на устройство одной транзакцией (чек виден сразу, остаток
/// уменьшается сразу), а на сервер уходит один документ `sale` — сервер
/// проводит его атомарно функцией `post_sale`.
final class PowerSyncSaleRepository implements SaleRepository {
  new({
    required this._db,
    required this._currentUserId,
    required this._seesCosts,
    String Function()? newId,
    DateTime Function()? clock,
  }) : _newId = newId ?? uuid.v4,
       _clock = clock ?? DateTime.now;

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;
  final Stream<bool> Function() _seesCosts;
  final String Function() _newId;
  final DateTime Function() _clock;

  @override
  Future<Result<String, SaleFailure>> completeSale(
    WorkLocation location,
    SaleDraft draft,
  ) async {
    // Телефон мог уйти с другой кассы, пока чек собирали.
    for (final line in draft.lines) {
      final unitId = line.unitId;
      if (unitId == null) continue;
      final row = await _db.getOptional(
        "SELECT 1 FROM serial_units WHERE id = ? AND status = 'in_stock' "
        'AND location_id = ?',
        [unitId, location.id],
      );
      if (row == null) return Err(UnitNotAvailable(line.imei));
    }

    final saleId = _newId();
    final shiftId = await openShiftId(_db, location.id);
    final nowTime = _clock().toUtc();
    final now = nowTime.toIso8601String();
    final userId = _currentUserId();
    final currency = draft.toPay.currency.code;

    final customer = switch (draft.customer) {
      final c? => Customer(
        id: c.id ?? _newId(),
        name: c.name.trim(),
        phone: c.phone?.trim(),
      ),
      null => null,
    };

    final lines = [
      for (final line in draft.lines)
        {
          'id': _newId(),
          'variant_id': line.variant.variantId,
          'serial_unit_id': ?line.unitId,
          'qty': line.qty,
          'unit_price_minor': line.unitPrice.amountMinor,
          'discount_minor': line.discount?.amountMinor ?? 0,
        },
    ];

    final tradeIn = switch (draft.tradeIn) {
      final t? => {
        'id': _newId(),
        'variant_id': t.variant.variantId,
        'serial_unit_id': _newId(),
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
            'id': _newId(),
            'kind': terms.installment ? 'installment' : 'debt',
            'principal_minor': debtAmount.amountMinor,
            'due_date': ?_date(
              terms.installment ? schedule.lastOrNull?.dueDate : terms.dueDate,
            ),
            if (schedule.isNotEmpty)
              'schedule': [
                for (final step in schedule)
                  {
                    'seq': step.seq,
                    'due_date': _date(step.dueDate),
                    'amount_minor': step.amount.amountMinor,
                  },
              ],
          };

    final payments = [
      for (final MapEntry(:key, :value) in draft.payments.entries)
        {'id': _newId(), 'method': key.code, 'amount_minor': value.amountMinor},
      if (draft.tradeIn case final t?)
        {
          'id': _newId(),
          'method': 'trade_in',
          'amount_minor': t.valuation.amountMinor,
        },
      if (draft.exchangeUsed case final used? when used.isPositive)
        {
          'id': _newId(),
          'method': 'exchange',
          'amount_minor': used.amountMinor,
        },
    ];

    // Обмен: возвращаемые строки старого чека, у каждой — своя новая id.
    final exchange = draft.exchange;
    final exchangeId = exchange == null ? null : _newId();
    final returned = <RefundLinePick>[
      if (exchange != null)
        for (final line in exchange.sale.lines)
          if ((exchange.lines[line.id] ?? 0) > 0)
            (id: _newId(), line: line, qty: exchange.lines[line.id]!),
    ];

    await _db.writeTransaction((tx) async {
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
              _date(step.dueDate),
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
    });
    return Ok(saleId);
  }

  @override
  Future<List<Customer>> searchCustomers(String query) async {
    final rows = await _db.getAll(
      "SELECT id, name, phone FROM contacts WHERE kind = 'customer' "
      'AND archived_at IS NULL ORDER BY updated_at DESC LIMIT 500',
    );
    final words = query.toLowerCase().split(' ').where((w) => w.isNotEmpty);
    final digits = query.replaceAll(RegExp(r'\D'), '');
    return [
      for (final row in rows)
        if (words.every(
              (w) => (row['name'] as String? ?? '').toLowerCase().contains(w),
            ) ||
            (digits.length >= 3 &&
                (row['phone'] as String? ?? '').contains(digits)))
          Customer(
            id: row['id']! as String,
            name: row['name'] as String? ?? '',
            phone: row['phone'] as String?,
          ),
    ].take(20).toList();
  }

  @override
  Stream<bool> watchCanDiscountBelowMin() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(false);
    return _db
        .watch(
          'SELECT role FROM memberships WHERE user_id = ? AND is_active = 1 '
          'LIMIT 1',
          parameters: [userId],
        )
        .map(
          (rows) =>
              rows.isNotEmpty &&
              (rows.first['role'] == 'owner' || rows.first['role'] == 'admin'),
        )
        .distinct();
  }

  @override
  Stream<List<DebtSummary>> watchDebts() => _db
      .watch(
        '''
        SELECT d.id, d.kind, d.principal_minor, d.currency, d.due_date,
               d.created_at, c.name, c.phone,
               d.principal_minor - $debtLeftSql AS paid_minor,
               (SELECT p.name FROM sale_lines sl
                  JOIN product_variants v ON v.id = sl.variant_id
                  JOIN products p ON p.id = v.product_id
                 WHERE sl.sale_id = d.sale_id LIMIT 1) AS item
        FROM debts d
        LEFT JOIN contacts c ON c.id = d.contact_id
        WHERE d.status = 'open'
        ORDER BY d.created_at DESC
        ''',
        triggerOnTables: const [
          'debts',
          'debt_payments',
          'installment_schedule',
          'contacts',
          'refunds',
        ],
      )
      .asyncMap((rows) async {
        final steps = await _db.getAll(
          'SELECT debt_id, due_date, amount_minor, paid_minor '
          'FROM installment_schedule ORDER BY debt_id, seq',
        );
        final byDebt = <String, List<Map<String, Object?>>>{};
        for (final step in steps) {
          (byDebt[step['debt_id']! as String] ??= []).add(step);
        }
        return [
          for (final row in rows) _debtFrom(row, byDebt[row['id']] ?? const []),
        ];
      });

  DebtSummary _debtFrom(
    Map<String, Object?> row,
    List<Map<String, Object?>> steps,
  ) {
    final currency =
        Currency.fromCode(row['currency'] as String? ?? 'KGS') ?? Currency.kgs;
    final principal = Money(row['principal_minor'] as int? ?? 0, currency);
    final paid = Money(row['paid_minor'] as int? ?? 0, currency);
    // Платежи гасят график по порядку — так же, как на сервере.
    var left = paid.amountMinor;
    var paidSteps = 0;
    DateTime? nextDue;
    Money? nextAmount;
    for (final step in steps) {
      final amount = step['amount_minor'] as int? ?? 0;
      if (left >= amount) {
        left -= amount;
        paidSteps++;
        continue;
      }
      nextDue = _parse(step['due_date']);
      nextAmount = Money(amount - left, currency);
      break;
    }
    if (steps.isEmpty) {
      nextDue = _parse(row['due_date']);
      nextAmount = principal - paid;
    }
    return DebtSummary(
      id: row['id']! as String,
      customerName: row['name'] as String? ?? '',
      customerPhone: row['phone'] as String?,
      item: row['item'] as String?,
      principal: principal,
      paid: paid,
      installment: row['kind'] == 'installment',
      createdAt: _parse(row['created_at']) ?? _clock().toUtc(),
      nextDue: nextDue,
      nextAmount: nextAmount,
      paidSteps: paidSteps,
      totalSteps: steps.length,
    );
  }

  @override
  Future<Result<String, SaleFailure>> payDebt(
    String debtId,
    PaymentMethod method,
    Money amount,
  ) async {
    final row = await _db.getOptional(
      'SELECT d.org_id, d.principal_minor, d.location_id, '
      'd.principal_minor - $debtLeftSql AS paid FROM debts d WHERE d.id = ?',
      [debtId],
    );
    if (row == null) return const Err(DebtPaymentInvalid());
    final rest = (row['principal_minor']! as int) - (row['paid']! as int);
    if (!amount.isPositive || amount.amountMinor > rest) {
      return const Err(DebtPaymentInvalid());
    }
    final id = _newId();
    final now = _clock().toUtc().toIso8601String();
    final shiftId = switch (row['location_id']) {
      final String location => await openShiftId(_db, location),
      _ => null,
    };
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO debt_payments (id, org_id, debt_id, shift_id, method, '
        'amount_minor, currency, paid_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          id,
          row['org_id'],
          debtId,
          shiftId,
          method.code,
          amount.amountMinor,
          amount.currency.code,
          now,
        ],
      );
      if (amount.amountMinor == rest) {
        await tx.execute("UPDATE debts SET status = 'paid' WHERE id = ?", [
          debtId,
        ]);
      }
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) '
        "VALUES (?, 'debt_payment', ?)",
        [
          id,
          jsonEncode({
            'id': id,
            'debt_id': debtId,
            'shift_id': ?shiftId,
            'method': method.code,
            'amount_minor': amount.amountMinor,
            'paid_at': now,
          }),
        ],
      );
    });
    return Ok(id);
  }

  @override
  Stream<SalesStats> watchStats({
    required DateTime from,
    required int days,
    String? locationId,
  }) {
    final start = from.toUtc();
    final previous = start.subtract(Duration(days: days));
    return _db
        .watch(
          // Прибыль — одной сводкой по строкам и только за текущий период:
          // подзапрос на каждый чек за 30 дней стоил полсекунды.
          '''
          SELECT s.id, s.completed_at, s.total_minor, pr.profit_minor
          FROM sales s
          LEFT JOIN (
            SELECT sl.sale_id,
                   SUM(sl.total_minor - c.unit_cost_minor * sl.qty)
                     AS profit_minor
            -- CROSS JOIN держит порядок: сначала чеки периода по индексу
            -- даты, потом их строки. Иначе SQLite шёл по всем строкам.
            FROM sales s2
            CROSS JOIN sale_lines sl ON sl.sale_id = s2.id
            JOIN sale_line_costs c ON c.id = sl.id
            WHERE s2.status = 'completed' AND s2.completed_at >= ?
              AND (? IS NULL OR s2.location_id = ?)
            GROUP BY sl.sale_id
          ) pr ON pr.sale_id = s.id
          WHERE s.status = 'completed' AND s.completed_at >= ?
            AND (? IS NULL OR s.location_id = ?)
          ''',
          parameters: [
            _date(start.subtract(const Duration(days: 1))),
            locationId,
            locationId,
            _date(previous.subtract(const Duration(days: 1))),
            locationId,
            locationId,
          ],
          triggerOnTables: const ['sales', 'sale_lines', 'sale_line_costs'],
        )
        .asyncMap((rows) async {
          final sees = await _seesCosts().first;
          var revenue = 0;
          var before = 0;
          int? profit;
          var checks = 0;
          final daily = List.filled(days, 0);
          for (final row in rows) {
            final at = _parse(row['completed_at']);
            if (at == null) continue;
            final total = row['total_minor'] as int? ?? 0;
            if (!at.isBefore(start)) {
              revenue += total;
              checks++;
              final index = at.difference(start).inDays;
              if (index >= 0 && index < days) daily[index] += total;
              if (row['profit_minor'] case final int p) {
                profit = (profit ?? 0) + p;
              }
            } else if (!at.isBefore(previous)) {
              before += total;
            }
          }
          return SalesStats(
            revenue: Money(revenue, Currency.kgs),
            checks: checks,
            daily: daily,
            profit: sees && profit != null ? Money(profit, Currency.kgs) : null,
            previousRevenue: Money(before, Currency.kgs),
          );
        });
  }

  @override
  Stream<SalesLeaders> watchLeaders({
    required DateTime from,
    String? locationId,
    int limit = 5,
  }) {
    final start = from.toUtc();
    // Даты в базе бывают в разных записях (с «T» и с пробелом), поэтому
    // SQL отбирает с запасом в сутки по индексу, а точную границу и суммы
    // считаем здесь. За месяц это сотни строк.
    final bound = _date(start.subtract(const Duration(days: 1)));
    return _db
        .watch(
          '''
          SELECT s.id, s.seller_id, s.total_minor, s.completed_at,
                 sl.variant_id, sl.qty, sl.total_minor AS line_minor,
                 p.name AS product, v.name AS variant
          FROM sales s
          CROSS JOIN sale_lines sl ON sl.sale_id = s.id
          LEFT JOIN product_variants v ON v.id = sl.variant_id
          LEFT JOIN products p ON p.id = v.product_id
          WHERE s.status = 'completed' AND s.completed_at >= ?
            AND (? IS NULL OR s.location_id = ?)
          ''',
          parameters: [bound, locationId, locationId],
          triggerOnTables: const [
            'sales',
            'sale_lines',
            'refunds',
            'profiles',
            'products',
            'product_variants',
          ],
        )
        .asyncMap((lines) async {
          final refunds = await _db.getAll(
            'SELECT created_by, created_at FROM refunds '
            'WHERE created_at >= ? AND (? IS NULL OR location_id = ?)',
            [bound, locationId, locationId],
          );
          final names = {
            for (final row in await _db.getAll(
              'SELECT id, full_name FROM profiles',
            ))
              row['id']! as String: row['full_name'] as String?,
          };
          return buildSalesLeaders(
            lines: lines,
            refunds: refunds,
            names: names,
            start: start,
            limit: limit,
          );
        });
  }

  @override
  Stream<List<ShiftAlert>> watchAlerts() => _db
      .watch(
        'SELECT id, kind, severity, payload, created_at FROM alerts '
        'WHERE resolved_at IS NULL ORDER BY created_at DESC LIMIT 200',
      )
      .map(
        (rows) => [
          for (final row in rows)
            ShiftAlert(
              id: row['id']! as String,
              kind: row['kind'] as String? ?? '',
              severity: row['severity'] as String? ?? 'warning',
              createdAt: _parse(row['created_at']) ?? _clock().toUtc(),
              payload: _json(row['payload']),
            ),
        ],
      );

  static Map<String, Object?> _json(Object? value) {
    if (value is! String || value.isEmpty) return const {};
    try {
      final decoded = jsonDecode(value);
      return decoded is Map<String, Object?> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  @override
  Future<void> resolveAlert(String id) async {
    final now = _clock().toUtc().toIso8601String();
    await _db.execute(
      'UPDATE alerts SET resolved_at = ?, resolved_by = ? WHERE id = ?',
      [now, _currentUserId(), id],
    );
  }

  @override
  Future<List<UnitOnHand>> unitsOnHand(
    String locationId,
    String variantId,
  ) async {
    final rows = await _db.getAll(
      "SELECT id, imei1 FROM serial_units WHERE status = 'in_stock' "
      'AND location_id = ? AND variant_id = ? ORDER BY received_at',
      [locationId, variantId],
    );
    return [
      for (final row in rows)
        (id: row['id']! as String, imei: row['imei1'] as String?),
    ];
  }

  static String? _date(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parse(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;
}
