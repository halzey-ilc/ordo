import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'money_view_model.g.dart';

/// За сколько дней показываем движение денег, считая сегодня.
enum MoneyPeriod {
  today(1),
  week(7),
  month(30);

  new(this.days);

  final int days;

  /// Полночь первого дня по времени телефона.
  DateTime from(DateTime now) =>
      DateTime(now.year, now.month, now.day - (days - 1));
}

/// Открытые долги и рассрочки покупателей.
@riverpod
Stream<List<DebtSummary>> openDebts(Ref ref) =>
    ref.watch(saleRepositoryProvider).watchDebts();

/// Движение денег всего магазина за период.
@riverpod
Stream<MoneyFlow> moneyFlow(Ref ref, MoneyPeriod period) {
  final now = DateTime.now();
  return ref
      .watch(saleRepositoryProvider)
      .watchFlow(
        from: period.from(now),
        to: DateTime(now.year, now.month, now.day + 1),
      );
}

@riverpod
Stream<List<DebtPayment>> debtPayments(Ref ref, String debtId) =>
    ref.watch(saleRepositoryProvider).watchDebtPayments(debtId);
