import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/stock.dart';

/// Способ оплаты (`payments.method`).
enum PaymentMethod {
  cash('cash'),
  mbank('mbank'),
  odengi('odengi'),
  card('card'),
  debt('debt');

  new(this.code);

  final String code;
}

/// Строка чека.
@immutable
final class CartLine {
  const new({
    required this.variant,
    required this.unitPrice,
    this.unitId,
    this.imei,
    this.qty = 1,
    this.discount,
  });

  final StockVariant variant;

  /// Телефон: конкретная единица со склада.
  final String? unitId;
  final String? imei;
  final int qty;

  /// Цена за штуку до скидки.
  final Money unitPrice;

  /// Скидка на всю строку.
  final Money? discount;

  Money get gross => unitPrice.times(qty);

  Money get total => discount == null ? gross : gross - discount!;

  /// Цена за штуку после скидки ниже минимальной.
  bool get belowMin => total < variant.minPrice.times(qty);

  /// Одинаковые позиции складываются, телефоны — никогда.
  bool sameItem(CartLine other) =>
      unitId == null &&
      other.unitId == null &&
      variant.variantId == other.variant.variantId;

  /// Строка со скидкой [percent] % от розницы; 0 — без скидки. Цена за
  /// штуку округляется до целых сомов. Без права продавать ниже минимальной
  /// цена не опускается ниже неё — тогда второе значение `true`.
  (CartLine, bool) withPercentDiscount(
    int percent, {
    required bool canGoBelowMin,
  }) {
    if (percent <= 0) return (copyWith(clearDiscount: true), false);
    var unit = unitPrice.discountByPercent(percent * 100).roundToMajor();
    final min = variant.minPrice;
    final clamped = !canGoBelowMin && min.isPositive && unit < min;
    if (clamped) unit = min;
    final off = gross - unit.times(qty);
    final line = off.isPositive
        ? copyWith(discount: off)
        : copyWith(clearDiscount: true);
    return (line, clamped);
  }

  CartLine copyWith({int? qty, Money? discount, bool clearDiscount = false}) =>
      CartLine(
        variant: variant,
        unitPrice: unitPrice,
        unitId: unitId,
        imei: imei,
        qty: qty ?? this.qty,
        discount: clearDiscount ? null : discount ?? this.discount,
      );
}

/// Телефон, который покупатель сдаёт в счёт покупки.
@immutable
final class TradeIn {
  const new({
    required this.variant,
    required this.valuation,
    this.imei,
    this.condition = 'used',
    this.batteryPct,
  });

  /// Модель принятого телефона из каталога.
  final StockVariant variant;
  final Imei? imei;
  final String condition;
  final int? batteryPct;

  /// Оценка — сумма, на которую уменьшается оплата.
  final Money valuation;
}

/// Покупатель: нужен для долга, рассрочки и чека в WhatsApp.
@immutable
final class Customer {
  const new({required this.name, this.phone, this.id});

  /// `null` — новый покупатель, id создаст устройство.
  final String? id;
  final String name;
  final String? phone;
}

/// Условия долга или рассрочки.
@immutable
final class DebtTerms {
  const new({required this.installment, this.months = 1, this.dueDate});

  /// `true` — рассрочка с графиком, `false` — долг до даты.
  final bool installment;
  final int months;
  final DateTime? dueDate;
}

/// Ошибки кассы.
sealed class SaleFailure extends Failure {
  const new();
}

final class CartEmpty extends SaleFailure {
  const new();

  @override
  String get debugMessage => 'Чек пустой';
}

/// Цена ниже минимальной: продавцу нельзя без владельца.
final class PriceBelowMin extends SaleFailure {
  const new(this.line);

  final CartLine line;

  @override
  String get debugMessage => 'Цена ниже минимальной: ${line.variant.title}';
}

/// Оплаты не сходятся с суммой к оплате.
final class PaymentsMismatch extends SaleFailure {
  const new(this.difference);

  /// Сколько не хватает (положительное) или лишнее (отрицательное).
  final Money difference;

  @override
  String get debugMessage => 'Оплата не сходится на $difference';
}

final class DebtNeedsCustomer extends SaleFailure {
  const new();

  @override
  String get debugMessage => 'Долг без покупателя';
}

/// Телефон уже продан или не в этой точке.
final class UnitNotAvailable extends SaleFailure {
  const new(this.imei);

  final String? imei;

  @override
  String get debugMessage => 'Телефон $imei недоступен';
}

/// Trade-in больше суммы покупки: сдачу деньгами касса не выдаёт.
final class TradeInTooLarge extends SaleFailure {
  const new();

  @override
  String get debugMessage => 'Trade-in больше суммы чека';
}

final class SaleNoLocation extends SaleFailure {
  const new();

  @override
  String get debugMessage => 'Нет точки продаж';
}

/// Платёж по долгу больше остатка или не больше нуля.
final class DebtPaymentInvalid extends SaleFailure {
  const new();

  @override
  String get debugMessage => 'Неверная сумма платежа по долгу';
}
