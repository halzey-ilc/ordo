import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/sales_row_utils.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';

/// Долг из строки базы и шагов графика.
///
/// Платежи гасят график по порядку, так же как на сервере: так «следующий
/// платёж» на телефоне совпадает с тем, что посчитает сервер.
DebtSummary debtSummaryFrom(
  Map<String, Object?> row,
  List<Map<String, Object?>> steps, {
  required DateTime fallbackTime,
}) {
  final currency =
      Currency.fromCode(row['currency'] as String? ?? 'KGS') ?? Currency.kgs;
  final principal = Money(row['principal_minor'] as int? ?? 0, currency);
  final paid = Money(row['paid_minor'] as int? ?? 0, currency);
  // Платежи гасят график по порядку — так же, как на сервере.
  var left = paid.amountMinor;
  var paidSteps = 0;
  DateTime? nextDue;
  Money? nextAmount;
  final plan = <DebtStep>[];
  for (final step in steps) {
    final amount = step['amount_minor'] as int? ?? 0;
    final covered = left < amount ? left : amount;
    left -= covered;
    final due = parseDay(step['due_date']);
    if (covered == amount) {
      paidSteps++;
    } else {
      nextDue ??= due;
      nextAmount ??= Money(amount - covered, currency);
    }
    if (due != null) {
      plan.add(
        DebtStep(
          due: due,
          amount: Money(amount, currency),
          paid: Money(covered, currency),
        ),
      );
    }
  }
  if (steps.isEmpty) {
    nextDue = parseDay(row['due_date']);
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
    createdAt: parseUtc(row['created_at']) ?? fallbackTime,
    nextDue: nextDue,
    nextAmount: nextAmount,
    paidSteps: paidSteps,
    totalSteps: steps.length,
    steps: plan,
  );
}
