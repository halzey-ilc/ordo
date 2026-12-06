import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shift_view_model.g.dart';

/// Открытая смена текущей точки.
@riverpod
Stream<Shift?> currentShift(Ref ref) {
  final location = ref.watch(currentLocationProvider);
  if (location == null) return Stream.value(null);
  return ref.watch(shiftRepositoryProvider).watchOpenShift(location.id);
}

@riverpod
Stream<ShiftSummary> shiftSummary(Ref ref, Shift shift) =>
    ref.watch(shiftRepositoryProvider).watchSummary(shift);

/// Чеки точки за последние [days] дней.
@riverpod
Stream<List<SaleRecord>> salesHistory(Ref ref, int days) {
  final location = ref.watch(currentLocationProvider);
  final now = DateTime.now();
  return ref
      .watch(shiftRepositoryProvider)
      .watchSales(
        from: DateTime(now.year, now.month, now.day - (days - 1)),
        locationId: location?.id,
      );
}

/// Один чек по id: открывается из истории, сколько бы ему ни было.
@riverpod
Stream<SaleRecord?> saleRecord(Ref ref, String id) =>
    ref.watch(shiftRepositoryProvider).watchSale(id);

/// Расходы за последние 30 дней.
@riverpod
Stream<List<Expense>> recentExpenses(Ref ref) {
  final now = DateTime.now();
  return ref
      .watch(shiftRepositoryProvider)
      .watchExpenses(DateTime(now.year, now.month, now.day - 29));
}
