import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/shift.dart';

/// Платёж графика рассрочки.
@immutable
final class InstallmentStep {
  const new({required this.seq, required this.dueDate, required this.amount});

  final int seq;
  final DateTime dueDate;
  final Money amount;
}

/// Проверенный чек, готовый к проведению. Создаётся только через [create]:
/// чек, где оплата не сходится или цена ниже минимума, не существует.
@immutable
final class SaleDraft {
  const new _({
    required this.lines,
    required this.payments,
    required this.goods,
    required this.toPay,
    this.tradeIn,
    this.customer,
    this.debtTerms,
    this.exchange,
    this.exchangeUsed,
    this.change,
  });

  static Result<SaleDraft, SaleFailure> create({
    required List<CartLine> lines,
    required Map<PaymentMethod, Money> payments,
    required bool allowBelowMin,
    TradeIn? tradeIn,
    Customer? customer,
    DebtTerms? debtTerms,
    ExchangeReturn? exchange,
  }) {
    if (lines.isEmpty) return const Err(CartEmpty());
    if (!allowBelowMin) {
      for (final line in lines) {
        if (line.belowMin) return Err(PriceBelowMin(line));
      }
    }
    final goods = Money.sum(lines.map((l) => l.total), Currency.kgs);
    final tradeValue = tradeIn?.valuation ?? const Money.zero(Currency.kgs);
    if (tradeValue > goods) return const Err(TradeInTooLarge());
    final afterTrade = goods - tradeValue;
    // Зачёт обмена покрывает чек целиком или частично; что не
    // поместилось — сдача покупателю.
    final credit = exchange?.credit ?? const Money.zero(Currency.kgs);
    final used = credit < afterTrade ? credit : afterTrade;
    final toPay = afterTrade - used;
    final paid = {
      for (final MapEntry(:key, :value) in payments.entries)
        if (value.isPositive) key: value,
    };
    final sum = Money.sum(paid.values, Currency.kgs);
    if (sum != toPay) return Err(PaymentsMismatch(toPay - sum));
    if (paid.containsKey(PaymentMethod.debt) &&
        (customer == null || customer.name.trim().isEmpty)) {
      return const Err(DebtNeedsCustomer());
    }
    return Ok(
      SaleDraft._(
        lines: List.unmodifiable(lines),
        payments: Map.unmodifiable(paid),
        goods: goods,
        toPay: toPay,
        tradeIn: tradeIn,
        customer: customer,
        exchange: exchange,
        exchangeUsed: exchange == null ? null : used,
        change: exchange == null ? null : credit - used,
        debtTerms: paid.containsKey(PaymentMethod.debt)
            ? debtTerms ?? const DebtTerms(installment: false)
            : null,
      ),
    );
  }

  final List<CartLine> lines;
  final Map<PaymentMethod, Money> payments;
  final TradeIn? tradeIn;
  final Customer? customer;
  final DebtTerms? debtTerms;

  /// Обмен по чеку: возвращённые строки и зачёт.
  final ExchangeReturn? exchange;

  /// Сколько зачёта ушло в этот чек.
  final Money? exchangeUsed;

  /// Зачёт больше нового чека: столько отдать покупателю наличными.
  final Money? change;

  /// Сумма товаров после скидок.
  final Money goods;

  /// К оплате: товары минус trade-in и зачёт обмена.
  final Money toPay;

  Money? get debtAmount => payments[PaymentMethod.debt];

  /// График рассрочки: равные платежи раз в месяц, остаток от деления —
  /// в последнем платеже, чтобы сумма сошлась до тыйына.
  List<InstallmentStep> schedule(DateTime today) {
    final debt = debtAmount;
    final terms = debtTerms;
    if (debt == null || terms == null || !terms.installment) return const [];
    final n = terms.months < 1 ? 1 : terms.months;
    final base = debt.amountMinor ~/ n;
    return [
      for (var i = 1; i <= n; i++)
        InstallmentStep(
          seq: i,
          dueDate: DateTime.utc(today.year, today.month + i, today.day),
          amount: Money(
            i == n ? debt.amountMinor - base * (n - 1) : base,
            debt.currency,
          ),
        ),
    ];
  }
}
