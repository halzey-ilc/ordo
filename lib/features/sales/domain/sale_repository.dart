import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/stock/stock.dart';

/// Долг или рассрочка покупателя для экрана «Долги».
@immutable
final class DebtSummary {
  const new({
    required this.id,
    required this.customerName,
    required this.principal,
    required this.paid,
    required this.installment,
    required this.createdAt,
    this.customerPhone,
    this.item,
    this.nextDue,
    this.nextAmount,
    this.paidSteps = 0,
    this.totalSteps = 0,
  });

  final String id;
  final String customerName;
  final String? customerPhone;

  /// Что купили: первая строка чека.
  final String? item;
  final Money principal;
  final Money paid;
  final bool installment;
  final DateTime createdAt;

  /// Ближайший неоплаченный платёж (или срок долга).
  final DateTime? nextDue;
  final Money? nextAmount;
  final int paidSteps;
  final int totalSteps;

  Money get rest => principal - paid;

  bool overdue(DateTime today) =>
      nextDue != null && _day(nextDue!).isBefore(_day(today));

  bool dueToday(DateTime today) =>
      nextDue != null && _day(nextDue!) == _day(today);

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}

/// Итоги продаж за период для главной владельца.
@immutable
final class SalesStats {
  const new({
    required this.revenue,
    required this.checks,
    required this.daily,
    this.profit,
    this.previousRevenue,
  });

  final Money revenue;

  /// `null` — себестоимость не видна (продавец) или не известна.
  final Money? profit;
  final int checks;

  /// Выручка по дням периода, для графика.
  final List<int> daily;

  /// Выручка за прошлый такой же период: для «+12% к вчера».
  final Money? previousRevenue;

  Money? get averageCheck => checks == 0
      ? null
      : Money(revenue.amountMinor ~/ checks, revenue.currency);
}

/// Сигнал «Контроль смены»: что владельцу стоит проверить.
@immutable
final class ShiftAlert {
  const new({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.severity = 'warning',
    this.payload = const {},
  });

  final String id;
  final String kind;
  final String severity;
  final DateTime createdAt;

  /// Подробности от сервера: суммы, количество, id чеков.
  final Map<String, Object?> payload;

  bool get isCritical => severity == 'critical';

  /// Целое из подробностей: суммы в тыйынах, штуки.
  int? intOf(String key) => switch (payload[key]) {
    final num n => n.toInt(),
    _ => null,
  };
}

abstract interface class SaleRepository {
  /// Проводит продажу: локально сразу, на сервер — одним документом.
  Future<Result<String, SaleFailure>> completeSale(
    WorkLocation location,
    SaleDraft draft,
  );

  /// Покупатели магазина по имени или телефону.
  Future<List<Customer>> searchCustomers(String query);

  /// Может ли пользователь продавать ниже минимальной цены.
  Stream<bool> watchCanDiscountBelowMin();

  Stream<List<DebtSummary>> watchDebts();

  Future<Result<String, SaleFailure>> payDebt(
    String debtId,
    PaymentMethod method,
    Money amount,
  );

  /// Итоги с [from] до сейчас, за [days] дней, по точке или всему магазину.
  Stream<SalesStats> watchStats({
    required DateTime from,
    required int days,
    String? locationId,
  });

  /// Нерешённые тревоги, новые сверху.
  Stream<List<ShiftAlert>> watchAlerts();

  /// Отметить тревогу решённой: исчезает сразу, на сервер — правкой строки.
  Future<void> resolveAlert(String id);

  /// Телефоны модели, которые лежат в точке.
  Future<List<UnitOnHand>> unitsOnHand(String locationId, String variantId);
}

/// Телефон на полке для выбора в кассе.
typedef UnitOnHand = ({String id, String? imei});
