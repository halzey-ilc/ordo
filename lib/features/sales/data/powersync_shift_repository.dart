import 'dart:convert';

import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';
import 'package:sqlite_async/sqlite_async.dart';

/// Открытая смена точки: продажи и платежи по долгам привязываются к ней.
Future<String?> openShiftId(SqliteReadContext db, String locationId) async {
  final row = await db.getOptional(
    "SELECT id FROM shifts WHERE location_id = ? AND status = 'open' "
    'ORDER BY opened_at DESC LIMIT 1',
    [locationId],
  );
  return row?['id'] as String?;
}

/// Смены, возвраты, расходы и история чеков в локальной базе.
final class PowerSyncShiftRepository implements ShiftRepository {
  new({
    required this._db,
    required this._currentUserId,
    String Function()? newId,
    DateTime Function()? clock,
  }) : _newId = newId ?? uuid.v4,
       _clock = clock ?? DateTime.now;

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;
  final String Function() _newId;
  final DateTime Function() _clock;

  static Money _som(Object? minor) =>
      Money((minor as num?)?.toInt() ?? 0, Currency.kgs);

  static DateTime? _parse(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  Future<void> _document(
    SqliteWriteContext tx,
    String id,
    String kind,
    Map<String, Object?> payload,
  ) => tx.execute(
    'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
    [id, kind, jsonEncode(payload)],
  );

  @override
  Stream<Shift?> watchOpenShift(String locationId) => _db
      .watch(
        'SELECT id, location_id, opened_at, opening_cash_minor FROM shifts '
        "WHERE location_id = ? AND status = 'open' "
        'ORDER BY opened_at DESC LIMIT 1',
        parameters: [locationId],
      )
      .map(
        (rows) => rows.isEmpty
            ? null
            : Shift(
                id: rows.first['id']! as String,
                locationId: rows.first['location_id']! as String,
                openedAt: _parse(rows.first['opened_at']) ?? _clock().toUtc(),
                openingCash: _som(rows.first['opening_cash_minor']),
              ),
      );

  @override
  Stream<bool?> watchLastCheck(String locationId, DateTime since) => _db
      .watch(
        'SELECT counted_cash_minor, expected_cash_minor FROM shifts '
        "WHERE location_id = ? AND status = 'closed' AND closed_at >= ? "
        'ORDER BY closed_at DESC LIMIT 1',
        parameters: [locationId, since.toUtc().toIso8601String()],
      )
      .map(
        (rows) => rows.isEmpty
            ? null
            : rows.first['counted_cash_minor'] ==
                  rows.first['expected_cash_minor'],
      );

  @override
  Stream<ShiftSummary> watchSummary(Shift shift) => _db
      .watch(
        '''
        SELECT p.method, SUM(p.amount_minor) AS amount,
               COUNT(DISTINCT s.id) AS checks
        FROM payments p JOIN sales s ON s.id = p.sale_id
        WHERE s.shift_id = ? AND s.status = 'completed'
        GROUP BY p.method
        ''',
        parameters: [shift.id],
        triggerOnTables: const [
          'payments',
          'sales',
          'debt_payments',
          'refunds',
          'expenses',
        ],
      )
      .asyncMap((rows) async {
        final byMethod = {
          for (final row in rows) row['method']! as String: _som(row['amount']),
        };
        final checks = await _db.get(
          'SELECT COUNT(*) AS n FROM sales WHERE shift_id = ? '
          "AND status = 'completed'",
          [shift.id],
        );
        final debt = await _db.get(
          'SELECT COALESCE(SUM(amount_minor), 0) AS v FROM debt_payments '
          "WHERE shift_id = ? AND method = 'cash'",
          [shift.id],
        );
        // Возвраты наличными и сдача при обмене — обе уходят из кассы.
        final refunds = await _db.get(
          "SELECT COALESCE(SUM(CASE WHEN method = 'cash' THEN amount_minor "
          "ELSE 0 END), 0) + COALESCE(SUM(CASE WHEN change_method = 'cash' "
          'THEN change_minor ELSE 0 END), 0) AS v FROM refunds '
          'WHERE shift_id = ?',
          [shift.id],
        );
        final expenses = await _db.get(
          'SELECT COALESCE(SUM(amount_minor), 0) AS v FROM expenses '
          'WHERE shift_id = ?',
          [shift.id],
        );
        return ShiftSummary(
          openingCash: shift.openingCash,
          cashSales: byMethod['cash'] ?? const Money.zero(Currency.kgs),
          cashDebtPayments: _som(debt['v']),
          cashRefunds: _som(refunds['v']),
          expenses: _som(expenses['v']),
          byMethod: byMethod,
          checks: (checks['n'] as num?)?.toInt() ?? 0,
        );
      });

  @override
  Future<Result<String, ShiftFailure>> openShift(
    WorkLocation location,
    Money openingCash,
  ) async {
    if (await openShiftId(_db, location.id) != null) {
      return const Err(ShiftAlreadyOpen());
    }
    final id = _newId();
    final now = _clock().toUtc().toIso8601String();
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO shifts (id, org_id, location_id, status, currency, '
        'opening_cash_minor, opened_by, opened_at, created_at) '
        "VALUES (?, ?, ?, 'open', 'KGS', ?, ?, ?, ?)",
        [
          id,
          location.orgId,
          location.id,
          openingCash.amountMinor,
          _currentUserId(),
          now,
          now,
        ],
      );
      await _document(tx, id, 'shift_open', {
        'id': id,
        'location_id': location.id,
        'opening_cash_minor': openingCash.amountMinor,
        'opened_at': now,
      });
    });
    return Ok(id);
  }

  @override
  Future<Result<Money, ShiftFailure>> closeShift(
    Shift shift,
    Money counted, {
    CloseReason? reason,
    String? note,
  }) async {
    final summary = await watchSummary(shift).first;
    final expected = summary.expectedCash;
    // Касса сошлась — причина ни к чему; так же решает и сервер.
    final balanced = counted == expected;
    final why = balanced ? null : reason?.code;
    final text = balanced
        ? null
        : switch (note?.trim()) {
            final t? when t.isNotEmpty => t,
            _ => null,
          };
    final now = _clock().toUtc().toIso8601String();
    await _db.writeTransaction((tx) async {
      await tx.execute(
        "UPDATE shifts SET status = 'closed', counted_cash_minor = ?, "
        'expected_cash_minor = ?, closed_by = ?, closed_at = ?, '
        'close_reason = ?, close_note = ? WHERE id = ?',
        [
          counted.amountMinor,
          expected.amountMinor,
          _currentUserId(),
          now,
          why,
          text,
          shift.id,
        ],
      );
      await _document(tx, _newId(), 'shift_close', {
        'id': shift.id,
        'counted_cash_minor': counted.amountMinor,
        'closed_at': now,
        'reason': ?why,
        'note': ?text,
      });
    });
    return Ok(expected);
  }

  @override
  Future<Result<String, ShiftFailure>> addExpense(
    WorkLocation location,
    ExpenseCategory category,
    Money amount, {
    String? note,
  }) async {
    if (!amount.isPositive) return const Err(ExpenseInvalid());
    final id = _newId();
    final shiftId = await openShiftId(_db, location.id);
    final now = _clock().toUtc().toIso8601String();
    final text = note?.trim();
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO expenses (id, org_id, location_id, shift_id, category, '
        'amount_minor, currency, spent_at, note, created_by, created_at) '
        "VALUES (?, ?, ?, ?, ?, ?, 'KGS', ?, ?, ?, ?)",
        [
          id,
          location.orgId,
          location.id,
          shiftId,
          category.code,
          amount.amountMinor,
          now,
          text,
          _currentUserId(),
          now,
        ],
      );
      await _document(tx, id, 'expense', {
        'id': id,
        'location_id': location.id,
        'shift_id': ?shiftId,
        'category': category.code,
        'amount_minor': amount.amountMinor,
        if (text != null && text.isNotEmpty) 'note': text,
        'spent_at': now,
      });
    });
    return Ok(id);
  }

  @override
  Stream<List<Expense>> watchExpenses(DateTime from) => _db
      .watch(
        'SELECT id, category, amount_minor, spent_at, note FROM expenses '
        'WHERE spent_at >= ? ORDER BY spent_at DESC',
        parameters: [from.toUtc().toIso8601String().substring(0, 10)],
      )
      .map(
        (rows) => [
          for (final row in rows)
            Expense(
              id: row['id']! as String,
              category: ExpenseCategory.fromCode(row['category'] as String?),
              amount: _som(row['amount_minor']),
              spentAt: _parse(row['spent_at']) ?? _clock().toUtc(),
              note: row['note'] as String?,
            ),
        ],
      );

  static const _saleTables = [
    'sales',
    'sale_lines',
    'refunds',
    'refund_lines',
    'debts',
    'debt_payments',
  ];

  static const _saleColumns = '''
    SELECT s.id, s.completed_at, s.total_minor, c.name
    FROM sales s LEFT JOIN contacts c ON c.id = s.customer_id
  ''';

  @override
  Stream<List<SaleRecord>> watchSales({
    required DateTime from,
    String? locationId,
  }) => _db
      .watch(
        // Точку фильтруем в запросе, до LIMIT: иначе чеки других точек
        // занимали бы место в двухстах последних.
        '''
        $_saleColumns
        WHERE s.status = 'completed' AND s.completed_at >= ?
          AND (? IS NULL OR s.location_id = ?)
        ORDER BY s.completed_at DESC
        LIMIT 200
        ''',
        // Сервер и устройство пишут время по-разному (пробел или T),
        // поэтому в запросе — граница по дате, точная — ниже.
        parameters: [
          from.toUtc().toIso8601String().substring(0, 10),
          locationId,
          locationId,
        ],
        triggerOnTables: _saleTables,
      )
      .asyncMap(
        (rows) async => [
          for (final sale in await _loadSales(rows))
            if (!sale.completedAt.isBefore(from.toUtc())) sale,
        ],
      );

  @override
  Stream<SaleRecord?> watchSale(String id) => _db
      .watch(
        "$_saleColumns WHERE s.id = ? AND s.status = 'completed'",
        parameters: [id],
        triggerOnTables: _saleTables,
      )
      .asyncMap((rows) async => (await _loadSales(rows)).firstOrNull);

  /// Строки, оплаты и возвраты всех чеков страницы — тремя запросами на
  /// всю страницу, а не тремя на каждый чек: история из двухсот чеков
  /// обновляется после каждой продажи, и 600 запросов давали заметный лаг.
  Future<List<SaleRecord>> _loadSales(List<Map<String, Object?>> rows) async {
    if (rows.isEmpty) return const [];
    final ids = jsonEncode([for (final r in rows) r['id']]);
    final lines = await _db.getAll(
      '''
      SELECT sl.id, sl.sale_id, sl.qty, sl.total_minor, p.name,
             v.name AS variant, su.imei1, COALESCE(r.qty, 0) AS refunded,
             COALESCE(r.amount, 0) AS refunded_amount
      FROM sale_lines sl
      LEFT JOIN product_variants v ON v.id = sl.variant_id
      LEFT JOIN products p ON p.id = v.product_id
      LEFT JOIN serial_units su ON su.id = sl.serial_unit_id
      LEFT JOIN (
        SELECT sale_line_id, SUM(qty) AS qty, SUM(amount_minor) AS amount
        FROM refund_lines
        GROUP BY sale_line_id
      ) r ON r.sale_line_id = sl.id
      WHERE sl.sale_id IN (SELECT value FROM json_each(?))
      ORDER BY sl.created_at
      ''',
      [ids],
    );
    final payments = await _db.getAll(
      'SELECT sale_id, method, SUM(amount_minor) AS v FROM payments '
      'WHERE sale_id IN (SELECT value FROM json_each(?)) '
      'GROUP BY sale_id, method',
      [ids],
    );
    // Возвращено — стоимость товара: выданное деньгами плюс погашенный долг.
    final refunds = await _db.getAll(
      'SELECT sale_id, SUM(amount_minor + '
      'COALESCE(debt_reduction_minor, 0)) AS v FROM refunds '
      'WHERE sale_id IN (SELECT value FROM json_each(?)) GROUP BY sale_id',
      [ids],
    );
    final debts = await _db.getAll(
      "SELECT sale_id, $debtLeftSql AS v FROM debts d WHERE d.status = 'open' "
      'AND d.sale_id IN (SELECT value FROM json_each(?))',
      [ids],
    );
    final debtBySale = {
      for (final d in debts) d['sale_id']! as String: _som(d['v']),
    };
    final linesBySale = <String, List<SaleLineRecord>>{};
    for (final l in lines) {
      (linesBySale[l['sale_id']! as String] ??= []).add(
        SaleLineRecord(
          id: l['id']! as String,
          title: switch ((l['name'] as String?, l['variant'] as String?)) {
            (final n?, final v?) when v.isNotEmpty => '$n · $v',
            (final n?, _) => n,
            _ => '—',
          },
          qty: (l['qty'] as num?)?.toInt() ?? 1,
          refundedQty: (l['refunded'] as num?)?.toInt() ?? 0,
          refundedAmount: _som(l['refunded_amount']),
          total: _som(l['total_minor']),
          imei: l['imei1'] as String?,
        ),
      );
    }
    final paymentsBySale = <String, Map<String, Money>>{};
    for (final p in payments) {
      (paymentsBySale[p['sale_id']! as String] ??= {})[p['method']! as String] =
          _som(p['v']);
    }
    final refundedBySale = {
      for (final r in refunds) r['sale_id']! as String: _som(r['v']),
    };
    return [
      for (final row in rows)
        if (_parse(row['completed_at']) case final at?)
          SaleRecord(
            id: row['id']! as String,
            completedAt: at,
            total: _som(row['total_minor']),
            customerName: row['name'] as String?,
            refunded:
                refundedBySale[row['id']] ?? const Money.zero(Currency.kgs),
            payments: paymentsBySale[row['id']] ?? const {},
            lines: linesBySale[row['id']] ?? const [],
            debtLeft: debtBySale[row['id']] ?? const Money.zero(Currency.kgs),
          ),
    ];
  }

  @override
  Future<Result<Money, ShiftFailure>> refund(
    SaleRecord sale,
    Map<String, int> lines,
    PaymentMethod method, {
    String? reason,
  }) async {
    final chosen = {
      for (final MapEntry(:key, :value) in lines.entries)
        if (value > 0) key: value,
    };
    if (chosen.isEmpty || method == PaymentMethod.debt) {
      return const Err(RefundEmpty());
    }
    final saleRow = await _db.getOptional(
      'SELECT org_id, location_id FROM sales WHERE id = ?',
      [sale.id],
    );
    if (saleRow == null) return const Err(RefundEmpty());
    final orgId = saleRow['org_id']! as String;
    final locationId = saleRow['location_id']! as String;
    var total = const Money.zero(Currency.kgs);
    final payloadLines = <Map<String, Object?>>[];
    for (final MapEntry(key: lineId, value: qty) in chosen.entries) {
      final line = sale.lines.firstWhere((l) => l.id == lineId);
      if (qty > line.refundableQty) return const Err(RefundTooMany());
      total += line.refundFor(qty);
      payloadLines.add({'id': _newId(), 'sale_line_id': lineId, 'qty': qty});
    }
    final id = _newId();
    final shiftId = await openShiftId(_db, locationId);
    final now = _clock().toUtc().toIso8601String();
    final text = reason?.trim();
    var payout = total;
    await _db.writeTransaction((tx) async {
      payout = await writeLocalRefund(
        tx,
        id: id,
        orgId: orgId,
        saleId: sale.id,
        locationId: locationId,
        shiftId: shiftId,
        kind: 'refund',
        method: method.code,
        reason: text,
        goods: total,
        lines: [
          for (final pl in payloadLines)
            (
              id: pl['id']! as String,
              line: sale.lines.firstWhere((l) => l.id == pl['sale_line_id']),
              qty: pl['qty']! as int,
            ),
        ],
        userId: _currentUserId(),
        now: now,
        newId: _newId,
      );
      await _document(tx, id, 'refund', {
        'id': id,
        'sale_id': sale.id,
        'shift_id': ?shiftId,
        'method': method.code,
        if (text != null && text.isNotEmpty) 'reason': text,
        'lines': payloadLines,
      });
    });
    return Ok(payout);
  }
}

/// Строка возврата: id новой строки, строка чека, сколько штук.
typedef RefundLinePick = ({String id, SaleLineRecord line, int qty});

/// Возврат на устройстве: запись возврата, строки, телефоны и остатки
/// обратно на склад. Общий для возврата и обмена по чеку.
///
/// [goods] — стоимость возвращаемого товара. Если чек был в долг, она
/// сначала гасит долг (как post_refund на сервере); возвращается сумма,
/// которую выдают покупателю.
Future<Money> writeLocalRefund(
  SqliteWriteContext tx, {
  required String id,
  required String orgId,
  required String saleId,
  required String locationId,
  required String? shiftId,
  required String kind,
  required String method,
  required Money goods,
  required List<RefundLinePick> lines,
  required String? userId,
  required String now,
  required String Function() newId,
  String? reason,
  String? exchangeSaleId,
  Money? change,
}) async {
  final changeMinor = change?.amountMinor ?? 0;
  final debt = await tx.getOptional(
    'SELECT d.id, $debtLeftSql AS rest, '
    '(SELECT COUNT(*) FROM debt_payments WHERE debt_id = d.id) AS payments '
    "FROM debts d WHERE d.sale_id = ? AND d.status = 'open'",
    [saleId],
  );
  final rest = (debt?['rest'] as num?)?.toInt() ?? 0;
  final reduction = rest <= 0
      ? 0
      : (goods.amountMinor < rest ? goods.amountMinor : rest);
  final payout = goods.amountMinor - reduction;
  await tx.execute(
    'INSERT INTO refunds (id, org_id, sale_id, location_id, shift_id, '
    'kind, reason, method, amount_minor, currency, created_by, created_at, '
    'exchange_sale_id, change_minor, change_method, debt_reduction_minor) '
    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'KGS', ?, ?, ?, ?, ?, ?)",
    [
      id,
      orgId,
      saleId,
      locationId,
      shiftId,
      kind,
      reason,
      method,
      payout,
      userId,
      now,
      exchangeSaleId,
      changeMinor,
      if (changeMinor > 0) 'cash' else null,
      reduction,
    ],
  );
  if (debt != null && reduction > 0 && reduction >= rest) {
    // Долг закрыт возвратом. Сервер решит так же: paid, если были оплаты.
    await tx.execute('UPDATE debts SET status = ? WHERE id = ?', [
      if ((debt['payments'] as num? ?? 0) > 0) 'paid' else 'cancelled',
      debt['id'],
    ]);
  }
  for (final pick in lines) {
    final line = pick.line;
    await tx.execute(
      'INSERT INTO refund_lines (id, org_id, refund_id, sale_line_id, '
      'qty, amount_minor, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        pick.id,
        orgId,
        id,
        line.id,
        pick.qty,
        line.refundFor(pick.qty).amountMinor,
        now,
      ],
    );
    final sl = await tx.get(
      'SELECT variant_id, serial_unit_id FROM sale_lines WHERE id = ?',
      [line.id],
    );
    if (sl['serial_unit_id'] case final String unitId) {
      await tx.execute(
        "UPDATE serial_units SET status = 'in_stock', sold_at = NULL, "
        'location_id = ?, updated_at = ? WHERE id = ?',
        [locationId, now, unitId],
      );
    }
    await addLocalStock(
      tx,
      orgId: orgId,
      locationId: locationId,
      variantId: sl['variant_id']! as String,
      qty: pick.qty,
      now: now,
      newId: newId,
    );
  }
  return Money(payout, goods.currency);
}

/// Остаток долга `d` (алиас таблицы debts): принцип минус оплаты минус
/// погашенное возвратами по чеку. Так же считает private.debt_left.
const debtLeftSql =
    '(d.principal_minor - '
    'COALESCE((SELECT SUM(amount_minor) FROM debt_payments '
    'WHERE debt_id = d.id), 0) - '
    'COALESCE((SELECT SUM(debt_reduction_minor) FROM refunds '
    'WHERE sale_id = d.sale_id), 0))';
