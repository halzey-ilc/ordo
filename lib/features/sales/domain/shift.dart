import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/stock/stock.dart';

/// Открытая смена в точке.
@immutable
final class Shift {
  const new({
    required this.id,
    required this.locationId,
    required this.openedAt,
    required this.openingCash,
  });

  final String id;
  final String locationId;
  final DateTime openedAt;
  final Money openingCash;

  @override
  bool operator ==(Object other) =>
      other is Shift && other.id == id && other.openingCash == openingCash;

  @override
  int get hashCode => Object.hash(id, openingCash);
}

/// Итоги смены: сколько наличных должно быть в кассе и откуда.
@immutable
final class ShiftSummary {
  const new({
    required this.openingCash,
    required this.cashSales,
    required this.cashDebtPayments,
    required this.cashRefunds,
    required this.expenses,
    required this.byMethod,
    required this.checks,
  });

  final Money openingCash;
  final Money cashSales;
  final Money cashDebtPayments;
  final Money cashRefunds;
  final Money expenses;

  /// Оплаты чеков смены по способам: `cash`, `mbank`, `debt`, `trade_in`…
  final Map<String, Money> byMethod;
  final int checks;

  /// Та же формула, что на сервере (`private.shift_expected_cash`).
  Money get expectedCash =>
      openingCash + cashSales + cashDebtPayments - cashRefunds - expenses;
}

/// Почему касса не сошлась при закрытии смены (`shifts.close_reason`).
enum CloseReason {
  change('change'),
  expense('expense'),
  receiptError('receipt_error'),
  unknown('unknown');

  new(this.code);

  final String code;
}

enum ExpenseCategory {
  rent('rent'),
  salary('salary'),
  taxi('taxi'),
  utilities('utilities'),
  supplies('supplies'),
  other('other');

  new(this.code);

  final String code;

  static ExpenseCategory fromCode(String? code) =>
      values.firstWhere((c) => c.code == code, orElse: () => other);
}

@immutable
final class Expense {
  const new({
    required this.id,
    required this.category,
    required this.amount,
    required this.spentAt,
    this.note,
  });

  final String id;
  final ExpenseCategory category;
  final Money amount;
  final DateTime spentAt;
  final String? note;
}

/// Строка проведённого чека.
@immutable
final class SaleLineRecord {
  const new({
    required this.id,
    required this.title,
    required this.qty,
    required this.refundedQty,
    required this.total,
    this.refundedAmount,
    this.imei,
  });

  final String id;
  final String title;
  final int qty;
  final int refundedQty;
  final Money total;

  /// Уже возвращено по строке (стоимость вернувшихся штук).
  final Money? refundedAmount;
  final String? imei;

  int get refundableQty => qty - refundedQty;

  /// Сумма за [count] штук — как считает сервер: пропорционально цене
  /// строки, а последние штуки забирают остаток от деления.
  Money refundFor(int count) {
    if (refundedQty + count >= qty) {
      return total - (refundedAmount ?? Money.zero(total.currency));
    }
    return Money(total.amountMinor * count ~/ qty, total.currency);
  }
}

/// Проведённый чек для истории и возврата.
@immutable
final class SaleRecord {
  const new({
    required this.id,
    required this.completedAt,
    required this.total,
    required this.lines,
    required this.payments,
    required this.refunded,
    this.customerName,
    this.debtLeft = const Money.zero(Currency.kgs),
  });

  final String id;
  final DateTime completedAt;
  final Money total;
  final List<SaleLineRecord> lines;
  final Map<String, Money> payments;
  final Money refunded;
  final String? customerName;

  /// Сколько покупатель ещё должен по этому чеку. Возврат сначала гасит
  /// долг, деньгами выдаётся остаток — как на сервере.
  final Money debtLeft;

  /// Стоимость возвращаемого товара [goods] → сколько гасит долг и сколько
  /// выдать покупателю.
  ({Money debt, Money payout}) refundSplit(Money goods) {
    final debt = debtLeft.amountMinor <= 0
        ? Money.zero(goods.currency)
        : goods.amountMinor < debtLeft.amountMinor
        ? goods
        : debtLeft;
    return (debt: debt, payout: goods - debt);
  }

  bool get fullyRefunded => lines.every((l) => l.refundableQty == 0);
}

/// Ошибки смен, возвратов и расходов.
sealed class ShiftFailure extends Failure {
  const new();
}

final class ShiftNoLocation extends ShiftFailure {
  const new();

  @override
  String get debugMessage => 'Нет точки';
}

final class ShiftAlreadyOpen extends ShiftFailure {
  const new();

  @override
  String get debugMessage => 'Смена уже открыта';
}

final class RefundEmpty extends ShiftFailure {
  const new();

  @override
  String get debugMessage => 'Нечего возвращать';
}

final class RefundTooMany extends ShiftFailure {
  const new();

  @override
  String get debugMessage => 'Больше, чем продано';
}

final class ExpenseInvalid extends ShiftFailure {
  const new();

  @override
  String get debugMessage => 'Неверная сумма расхода';
}

abstract interface class ShiftRepository {
  Stream<Shift?> watchOpenShift(String locationId);

  /// Сошлась ли касса на последнем закрытии с [since]. `null` — смену за
  /// это время не закрывали, сверять было нечего.
  Stream<bool?> watchLastCheck(String locationId, DateTime since);

  Stream<ShiftSummary> watchSummary(Shift shift);

  Future<Result<String, ShiftFailure>> openShift(
    WorkLocation location,
    Money openingCash,
  );

  /// Возвращает ожидаемую сумму наличных. [reason] и [note] сохраняются,
  /// только если касса не сошлась.
  Future<Result<Money, ShiftFailure>> closeShift(
    Shift shift,
    Money counted, {
    CloseReason? reason,
    String? note,
  });

  Future<Result<String, ShiftFailure>> addExpense(
    WorkLocation location,
    ExpenseCategory category,
    Money amount, {
    String? note,
  });

  Stream<List<Expense>> watchExpenses(DateTime from);

  Stream<List<SaleRecord>> watchSales({
    required DateTime from,
    String? locationId,
  });

  /// Один чек любой давности: экран чека из истории.
  Stream<SaleRecord?> watchSale(String id);

  /// [lines] — id строки чека → сколько штук вернуть.
  Future<Result<Money, ShiftFailure>> refund(
    SaleRecord sale,
    Map<String, int> lines,
    PaymentMethod method, {
    String? reason,
  });
}

/// Обмен: часть проданного чека возвращается в счёт новой покупки.
@immutable
final class ExchangeReturn {
  const new({required this.sale, required this.lines});

  /// Исходный чек.
  final SaleRecord sale;

  /// Строка исходного чека → сколько штук возвращают.
  final Map<String, int> lines;

  /// Стоимость возвращаемых штук в исходном чеке.
  Money get goods => Money.sum([
    for (final line in sale.lines)
      if ((lines[line.id] ?? 0) > 0) line.refundFor(lines[line.id]!),
  ], Currency.kgs);

  /// Сумма зачёта: стоимость штук минус то, что гасит долг по чеку.
  Money get credit => sale.refundSplit(goods).payout;

  int get count => lines.values.fold(0, (a, b) => a + b);
}
