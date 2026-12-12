import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/stock/stock.dart';

/// Платёж графика рассрочки.
@immutable
final class DebtStep {
  const new({required this.due, required this.amount, required this.paid});

  /// Календарный день без времени.
  final DateTime due;
  final Money amount;

  /// Сколько этого платежа уже закрыто внесёнными деньгами.
  final Money paid;

  Money get left => amount - paid;
  bool get isPaid => !left.isPositive;
}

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
    this.steps = const [],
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

  /// График рассрочки по порядку. У простого долга пусто.
  final List<DebtStep> steps;

  /// Ещё не закрытые платежи с датами: рассрочка — по графику, простой
  /// долг — один платёж в срок. Без срока — пусто.
  List<DebtStep> get upcoming => steps.isNotEmpty
      ? [
          for (final s in steps)
            if (!s.isPaid) s,
        ]
      : [
          if (nextDue case final due?)
            DebtStep(due: due, amount: principal, paid: paid),
        ];

  /// Сколько просрочено на [today]: все неоплаченные платежи, срок которых
  /// прошёл, а не только ближайший.
  Money overdueAmount(DateTime today) => Money.sum([
    for (final s in upcoming)
      if (_day(s.due).isBefore(_day(today))) s.left,
  ], principal.currency);

  /// На сколько дней опоздали. `0` — не просрочен.
  int daysLate(DateTime today) =>
      !overdue(today) ? 0 : _day(today).difference(_day(nextDue!)).inDays;

  Money get rest => principal - paid;

  bool overdue(DateTime today) =>
      nextDue != null && _day(nextDue!).isBefore(_day(today));

  bool dueToday(DateTime today) =>
      nextDue != null && _day(nextDue!) == _day(today);

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}

/// Внесённый платёж по долгу.
@immutable
final class DebtPayment {
  const new({
    required this.id,
    required this.method,
    required this.amount,
    required this.at,
  });

  final String id;
  final PaymentMethod method;
  final Money amount;
  final DateTime at;
}

/// Что за движение денег.
enum FlowKind { sale, debtPayment, refund, expense }

/// Одно движение: пришло или ушло, каким способом.
@immutable
final class MoneyMove {
  const new({
    required this.id,
    required this.kind,
    required this.method,
    required this.amount,
    required this.at,
    this.title,
  });

  final String id;
  final FlowKind kind;

  /// Расходы магазин платит из кассы, поэтому они наличные.
  final PaymentMethod method;

  /// Всегда больше нуля; направление — в [isIncome].
  final Money amount;
  final DateTime at;

  /// Покупатель, товар или вид расхода.
  final String? title;

  bool get isIncome => kind == FlowKind.sale || kind == FlowKind.debtPayment;
}

/// Деньги за период: сколько пришло и ушло и по каким счетам.
///
/// Это движение, а не остаток в банке: остаток знает только банк.
@immutable
final class MoneyFlow {
  const new(this.moves);

  /// Новые сверху.
  final List<MoneyMove> moves;

  Money _sum(bool Function(MoneyMove m) test) => Money.sum([
    for (final m in moves)
      if (test(m)) m.amount,
  ], Currency.kgs);

  Money get income => _sum((m) => m.isIncome);
  Money get outcome => _sum((m) => !m.isIncome);
  Money get net => income - outcome;

  /// Итог по счёту: пришло минус ушло.
  Money netBy(PaymentMethod method) =>
      _sum((m) => m.isIncome && m.method == method) -
      _sum((m) => !m.isIncome && m.method == method);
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
    this.previousDaily = const [],
  });

  final Money revenue;

  /// `null` — себестоимость не видна (продавец) или не известна.
  final Money? profit;
  final int checks;

  /// Выручка по дням периода, для графика.
  final List<int> daily;

  /// То же за прошлый период: бледные столбики рядом.
  final List<int> previousDaily;

  /// Выручка за прошлый такой же период: для «+12% к вчера».
  final Money? previousRevenue;

  Money? get averageCheck => checks == 0
      ? null
      : Money(revenue.amountMinor ~/ checks, revenue.currency);
}

/// Товар в отчёте «Что продаётся»: модель с вариантом, «iPhone 15 128 ГБ».
@immutable
final class TopProduct {
  const new({
    required this.name,
    required this.qty,
    required this.revenue,
    this.product,
  });

  final String name;

  /// Товар без варианта: запас считается по товару целиком.
  final String? product;
  final int qty;
  final Money revenue;
}

/// Продавец в отчёте: выручка, чеки и отмены за период.
@immutable
final class TopSeller {
  const new({
    required this.sellerId,
    required this.revenue,
    required this.checks,
    required this.refunds,
    this.name,
  });

  final String sellerId;

  /// `null` — имя не заполнено в профиле.
  final String? name;
  final Money revenue;
  final int checks;

  /// Возвраты и отмены, которые провёл продавец: повод присмотреться.
  final int refunds;
}

/// Лидеры периода для отчёта F-09.
@immutable
final class SalesLeaders {
  const new({
    this.products = const [],
    this.sellers = const [],
    this.payments = const {},
  });

  final List<TopProduct> products;
  final List<TopSeller> sellers;

  /// Сколько пришло каждым способом, крупные сверху.
  final Map<PaymentMethod, Money> payments;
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

  /// Платежи по долгу, новые сверху.
  Stream<List<DebtPayment>> watchDebtPayments(String debtId);

  /// Движение денег с [from] до [to] (не включая) по точке или всему магазину.
  Stream<MoneyFlow> watchFlow({
    required DateTime from,
    required DateTime to,
    String? locationId,
  });

  Future<Result<String, SaleFailure>> payDebt(
    String debtId,
    PaymentMethod method,
    Money amount,
  );

  /// Итоги за [days] дней, начиная с [from], по точке или всему магазину.
  Stream<SalesStats> watchStats({
    required DateTime from,
    required int days,
    String? locationId,
  });

  /// Что продаётся и кто продаёт с [from] до [to] или до сейчас, по точке или
  /// всему магазину. В каждом списке не больше [limit] строк, лучшие сверху.
  Stream<SalesLeaders> watchLeaders({
    required DateTime from,
    DateTime? to,
    String? locationId,
    int limit = 5,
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
