import 'dart:convert';

import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/data/debt_summary_mapper.dart';
import 'package:ordo/features/sales/data/money_flow_query.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/data/sale_document.dart';
import 'package:ordo/features/sales/data/sales_leaders_mapper.dart';
import 'package:ordo/features/sales/data/sales_row_utils.dart';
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
    final document = SaleDocument.build(
      saleId: saleId,
      location: location,
      draft: draft,
      shiftId: shiftId,
      userId: _currentUserId(),
      now: _clock().toUtc(),
      newId: _newId,
    );
    await _db.writeTransaction<void>(document.writeLocal);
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
          for (final row in rows)
            debtSummaryFrom(
              row,
              byDebt[row['id']] ?? const [],
              fallbackTime: _clock().toUtc(),
            ),
        ];
      });

  @override
  Stream<List<DebtPayment>> watchDebtPayments(String debtId) => _db
      .watch(
        'SELECT id, method, amount_minor, currency, paid_at '
        'FROM debt_payments WHERE debt_id = ? ORDER BY paid_at DESC',
        parameters: [debtId],
      )
      .map(
        (rows) => [
          for (final row in rows)
            DebtPayment(
              id: row['id']! as String,
              method: PaymentMethod.values.firstWhere(
                (m) => m.code == row['method'],
                orElse: () => PaymentMethod.cash,
              ),
              amount: Money(
                row['amount_minor'] as int? ?? 0,
                Currency.fromCode(row['currency'] as String? ?? 'KGS') ??
                    Currency.kgs,
              ),
              at: parseUtc(row['paid_at']) ?? _clock().toUtc(),
            ),
        ],
      );

  @override
  Stream<MoneyFlow> watchFlow({
    required DateTime from,
    required DateTime to,
    String? locationId,
  }) => watchMoneyFlow(_db, from: from, to: to, locationId: locationId);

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
    final end = start.add(Duration(days: days));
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
            sqlDate(start.subtract(const Duration(days: 1))),
            locationId,
            locationId,
            sqlDate(previous.subtract(const Duration(days: 1))),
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
          final past = List.filled(days, 0);
          for (final row in rows) {
            final at = parseUtc(row['completed_at']);
            if (at == null || !at.isBefore(end)) continue;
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
              past[at.difference(previous).inDays] += total;
            }
          }
          return SalesStats(
            revenue: Money(revenue, Currency.kgs),
            checks: checks,
            daily: daily,
            previousDaily: past,
            profit: sees && profit != null ? Money(profit, Currency.kgs) : null,
            previousRevenue: Money(before, Currency.kgs),
          );
        });
  }

  @override
  Stream<SalesLeaders> watchLeaders({
    required DateTime from,
    DateTime? to,
    String? locationId,
    int limit = 5,
  }) {
    // Складывает база: за месяц большого магазина это тысячи строк, и
    // разбирать их в Dart значило бы полсекунды в потоке интерфейса.
    // Первое условие отбирает по индексу с запасом в сутки, второе режет
    // точно по моменту.
    final bound = sqlDate(from.toUtc().subtract(const Duration(days: 1)));
    final start = sqlMomentValue(from);
    final end = to == null ? null : sqlMomentValue(to);
    String window(String column) =>
        '$column >= ? AND ${sqlMoment(column)} >= ? '
        'AND (? IS NULL OR ${sqlMoment(column)} < ?)';
    final saleWindow =
        "s.status = 'completed' AND ${window('s.completed_at')} "
        'AND (? IS NULL OR s.location_id = ?)';
    final params = [bound, start, end, end, locationId, locationId];
    return _db
        .watch(
          '''
          SELECT max(p.name) AS product, max(v.name) AS variant,
                 sum(sl.qty) AS qty, sum(sl.total_minor) AS minor
          FROM sales s
          CROSS JOIN sale_lines sl ON sl.sale_id = s.id
          LEFT JOIN product_variants v ON v.id = sl.variant_id
          LEFT JOIN products p ON p.id = v.product_id
          WHERE $saleWindow
          GROUP BY sl.variant_id
          ORDER BY minor DESC, qty DESC
          LIMIT ?
          ''',
          parameters: [...params, limit],
          triggerOnTables: const [
            'sales',
            'sale_lines',
            'payments',
            'refunds',
            'profiles',
            'products',
            'product_variants',
          ],
        )
        .asyncMap((products) async {
          final sellers = await _db.getAll(
            'SELECT s.seller_id, sum(s.total_minor) AS minor, '
            'count(*) AS checks FROM sales s '
            'WHERE $saleWindow AND s.seller_id IS NOT NULL '
            'GROUP BY s.seller_id',
            params,
          );
          final refunds = await _db.getAll(
            'SELECT created_by, count(*) AS n FROM refunds '
            "WHERE ${window('created_at')} AND created_by IS NOT NULL "
            'AND (? IS NULL OR location_id = ?) GROUP BY created_by',
            params,
          );
          final payments = await _db.getAll(
            'SELECT p.method, sum(p.amount_minor) AS minor '
            'FROM sales s CROSS JOIN payments p ON p.sale_id = s.id '
            'WHERE $saleWindow GROUP BY p.method',
            params,
          );
          final names = {
            for (final row in await _db.getAll(
              'SELECT id, full_name FROM profiles',
            ))
              row['id']! as String: row['full_name'] as String?,
          };
          return buildSalesLeaders(
            products: products,
            sellers: sellers,
            refunds: refunds,
            payments: payments,
            names: names,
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
              createdAt: parseUtc(row['created_at']) ?? _clock().toUtc(),
              payload: decodeJsonObject(row['payload']),
            ),
        ],
      );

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
}
