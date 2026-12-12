import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/sales_row_utils.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:powersync/powersync.dart';

/// Живые деньги за период одним запросом: оплаты чеков, платежи по долгам,
/// возвраты (и сдача при обмене) и расходы. «В долг» и trade-in — не деньги,
/// их здесь нет. Формула та же, что у сверки кассы в смене.
///
/// Параметры: граница с запасом в сутки и точка, по четыре раза.
const _sql = '''
  SELECT p.id, 'sale' AS kind, p.method, p.amount_minor AS minor,
         s.completed_at AS at, c.name AS title
  FROM sales s
  CROSS JOIN payments p ON p.sale_id = s.id
  LEFT JOIN contacts c ON c.id = s.customer_id
  WHERE s.status = 'completed' AND s.completed_at >= ?1
    AND (?2 IS NULL OR s.location_id = ?2)
    AND p.method NOT IN ('debt', 'trade_in')
  UNION ALL
  SELECT dp.id, 'debtPayment', dp.method, dp.amount_minor, dp.paid_at, c.name
  FROM debt_payments dp
  JOIN debts d ON d.id = dp.debt_id
  LEFT JOIN contacts c ON c.id = d.contact_id
  WHERE dp.paid_at >= ?1 AND (?2 IS NULL OR d.location_id = ?2)
  UNION ALL
  SELECT r.id, 'refund', r.method, r.amount_minor, r.created_at, NULL
  FROM refunds r
  WHERE r.created_at >= ?1 AND (?2 IS NULL OR r.location_id = ?2)
    AND r.amount_minor > 0 AND r.method IS NOT NULL
  UNION ALL
  SELECT r.id || '-change', 'refund', r.change_method, r.change_minor,
         r.created_at, NULL
  FROM refunds r
  WHERE r.created_at >= ?1 AND (?2 IS NULL OR r.location_id = ?2)
    AND r.change_minor > 0 AND r.change_method IS NOT NULL
  UNION ALL
  SELECT e.id, 'expense', 'cash', e.amount_minor, e.spent_at,
         COALESCE(e.note, e.category)
  FROM expenses e
  WHERE e.spent_at >= ?1 AND (?2 IS NULL OR e.location_id = ?2)
''';

Stream<MoneyFlow> watchMoneyFlow(
  PowerSyncDatabase db, {
  required DateTime from,
  required DateTime to,
  String? locationId,
}) {
  final start = from.toUtc();
  final end = to.toUtc();
  return db
      .watch(
        _sql,
        // Сервер и телефон пишут время по-разному (пробел или T): в запросе
        // граница по дате, точная — ниже.
        parameters: [
          sqlDate(start.subtract(const Duration(days: 1))),
          locationId,
        ],
        triggerOnTables: const [
          'sales',
          'payments',
          'debt_payments',
          'debts',
          'refunds',
          'expenses',
          'contacts',
        ],
      )
      .map((rows) {
        final moves = [
          for (final row in rows)
            if (parseUtc(row['at']) case final at?
                when !at.isBefore(start) && at.isBefore(end))
              MoneyMove(
                id: row['id']! as String,
                kind: FlowKind.values.byName(row['kind']! as String),
                method: PaymentMethod.values.firstWhere(
                  (m) => m.code == row['method'],
                  orElse: () => PaymentMethod.cash,
                ),
                amount: Money(row['minor'] as int? ?? 0, Currency.kgs),
                at: at,
                title: row['title'] as String?,
              ),
        ]..sort((a, b) => b.at.compareTo(a.at));
        return MoneyFlow(moves);
      });
}
