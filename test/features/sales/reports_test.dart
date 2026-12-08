import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/reports_screen.dart';

SalesStats _stats(int now, int? before) => SalesStats(
  revenue: Money.major(now, Currency.kgs),
  previousRevenue: before == null ? null : Money.major(before, Currency.kgs),
  checks: 1,
  daily: const [],
);

void main() {
  test('рост и падение выручки к прошлому периоду', () {
    expect(revenueChangePercent(_stats(112, 100)), 12);
    expect(revenueChangePercent(_stats(50, 100)), -50);
  });

  test('без прошлого периода сравнения нет', () {
    expect(revenueChangePercent(_stats(100, null)), isNull);
    expect(revenueChangePercent(_stats(100, 0)), isNull);
  });
}
