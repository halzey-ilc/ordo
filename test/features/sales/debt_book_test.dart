import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/debt_summary_mapper.dart';
import 'package:ordo/features/sales/domain/debt_book.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';

Money _som(int v) => Money.major(v, Currency.kgs);

DebtSummary _debt(
  String id,
  int principal, {
  int paid = 0,
  String? due,
  List<(String, int)> steps = const [],
}) => debtSummaryFrom(
  {
    'id': id,
    'principal_minor': principal * 100,
    'paid_minor': paid * 100,
    'currency': 'KGS',
    'due_date': due,
    'name': id,
  },
  [
    for (final (date, amount) in steps)
      {'due_date': date, 'amount_minor': amount * 100},
  ],
  fallbackTime: DateTime(2026, 12),
);

void main() {
  final today = DateTime(2026, 12, 12, 18);

  test('график: оплаченное закрывает шаги по порядку, остаток — частично', () {
    final debt = _debt(
      'а',
      30000,
      paid: 15000,
      steps: [
        ('2026-11-10', 10000),
        ('2026-12-10', 10000),
        ('2027-01-10', 10000),
      ],
    );
    expect(debt.steps.map((s) => s.isPaid), [true, false, false]);
    expect(debt.steps[1].left, _som(5000));
    expect(debt.paidSteps, 1);
    expect(debt.nextAmount, _som(5000));
    expect(debt.overdueAmount(today), _som(5000));
    expect(debt.daysLate(today), 2);
  });

  test('просрочено несколько платежей — считаем все, а не ближайший', () {
    final debt = _debt(
      'а',
      30000,
      steps: [
        ('2026-10-10', 10000),
        ('2026-11-10', 10000),
        ('2027-01-10', 10000),
      ],
    );
    expect(debt.overdueAmount(today), _som(20000));
  });

  test('книга: просрочено, неделя, месяц и порядок должников', () {
    final book = DebtBook([
      _debt('без срока', 1000),
      _debt('завтра', 2000, due: '2026-12-13'),
      _debt('опоздал', 3000, due: '2026-12-01'),
      _debt('через неделю', 4000, due: '2026-12-19'),
      _debt('последний день недели', 5000, due: '2026-12-18'),
    ], today);
    expect(book.total, _som(15000));
    expect(book.overdueTotal, _som(3000));
    expect(book.weekTotal, _som(7000), reason: '19-е уже за неделей');
    expect(book.on(DateTime(2026, 12, 13)).single.debt.id, 'завтра');
    expect(book.monthTotals(DateTime(2026, 12)), {
      1: _som(3000),
      13: _som(2000),
      18: _som(5000),
      19: _som(4000),
    });
    expect(book.byUrgency.first.id, 'опоздал');
    expect(book.byUrgency.last.id, 'без срока');
  });
}
