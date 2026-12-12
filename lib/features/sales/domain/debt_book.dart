import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';

/// Ожидаемый платёж: чей долг и какой шаг графика.
typedef DuePayment = ({DebtSummary debt, DebtStep step});

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// Открытые долги магазина одной книгой: сколько ждём, от кого и когда.
final class DebtBook {
  new(this.debts, DateTime today) : today = _day(today);

  final List<DebtSummary> debts;
  final DateTime today;

  Money _sum(Iterable<Money> items) => Money.sum(items, Currency.kgs);

  Money get total => _sum(debts.map((d) => d.rest));

  /// Все ожидаемые платежи по дате, просроченные первыми.
  late final List<DuePayment> payments = [
    for (final debt in debts)
      for (final step in debt.upcoming) (debt: debt, step: step),
  ]..sort((a, b) => a.step.due.compareTo(b.step.due));

  List<DuePayment> get overdue => [
    for (final p in payments)
      if (_day(p.step.due).isBefore(today)) p,
  ];

  Money get overdueTotal => _sum(overdue.map((p) => p.step.left));

  /// Сегодня и ещё шесть дней, без просроченного.
  List<DuePayment> get week {
    final end = DateTime(today.year, today.month, today.day + 7);
    return [
      for (final p in payments)
        if (!_day(p.step.due).isBefore(today) && _day(p.step.due).isBefore(end))
          p,
    ];
  }

  Money get weekTotal => _sum(week.map((p) => p.step.left));

  List<DuePayment> on(DateTime day) => [
    for (final p in payments)
      if (_day(p.step.due) == _day(day)) p,
  ];

  /// Сколько ждём по дням месяца [month].
  Map<int, Money> monthTotals(DateTime month) {
    final totals = <int, Money>{};
    for (final p in payments) {
      final due = p.step.due;
      if (due.year != month.year || due.month != month.month) continue;
      totals[due.day] =
          (totals[due.day] ?? const Money.zero(Currency.kgs)) + p.step.left;
    }
    return totals;
  }

  /// Должники: самые опоздавшие первыми, потом по ближайшему сроку,
  /// долги без срока — в конце.
  List<DebtSummary> get byUrgency => [...debts]
    ..sort((a, b) {
      final (dueA, dueB) = (a.nextDue, b.nextDue);
      if (dueA == null && dueB == null) return b.rest.compareTo(a.rest);
      if (dueA == null) return 1;
      if (dueB == null) return -1;
      final byDue = _day(dueA).compareTo(_day(dueB));
      return byDue != 0 ? byDue : b.rest.compareTo(a.rest);
    });
}
