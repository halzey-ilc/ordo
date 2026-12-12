import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sales/data/debt_summary_mapper.dart';

void main() {
  // Ловит сдвиг на день только в поясе восточнее UTC:
  // TZ=Asia/Bishkek flutter test test/features/sales/debt_due_test.dart
  test('срок долга — календарный день: сегодня ещё не просрочен', () {
    final debt = debtSummaryFrom(
      const {
        'id': 'd',
        'principal_minor': 100000,
        'currency': 'KGS',
        'due_date': '2026-12-12',
      },
      const [],
      fallbackTime: DateTime(2026, 12),
    );
    expect(debt.nextDue, DateTime.utc(2026, 12, 12));
    expect(debt.dueToday(DateTime(2026, 12, 12, 18)), isTrue);
    expect(debt.overdue(DateTime(2026, 12, 12, 18)), isFalse);
    expect(debt.overdue(DateTime(2026, 12, 13, 9)), isTrue);
  });
}
