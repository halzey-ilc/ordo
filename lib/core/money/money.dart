import 'package:meta/meta.dart';
import 'package:ordo/core/money/currency.dart';
import 'package:ordo/core/money/fx_rate.dart';
import 'package:ordo/core/money/rounding.dart';

export 'package:ordo/core/money/currency.dart';
export 'package:ordo/core/money/fx_rate.dart';

/// Денежная сумма: целое число минимальных единиц (тыйынов) и валюта.
///
/// Почему не `double`: двоичная дробь не представляет 0,1 точно, и
/// `0.1 + 0.2 != 0.3`. На тысячах чеков такие ошибки дают расхождение кассы,
/// а касса обязана сходиться до тыйына. Целые тыйыны складываются точно.
///
/// Почему валюта внутри суммы: закупка бывает в USD, продажа в сомах, и
/// сложить их без курса — тихая ошибка в прибыли. Здесь это невозможно:
/// операции с разными валютами бросают [CurrencyMismatchError].
@immutable
final class Money implements Comparable<Money> {
  /// Сумма в минимальных единицах: `Money(6799000, Currency.kgs)` — 67 990 сом.
  const new(this.amountMinor, this.currency);

  /// Сумма списка. [currency] нужна, чтобы пустой список дал ноль в нужной
  /// валюте, а не ошибку.
  factory sum(Iterable<Money> items, Currency currency) =>
      items.fold(Money.zero(currency), (total, item) => total + item);

  /// Сумма в целых единицах: `Money.major(67990, Currency.kgs)`.
  new major(int amount, Currency currency)
    : this(amount * currency.minorPerMajor, currency);

  const new zero(Currency currency) : this(0, currency);

  /// Количество минимальных единиц (тыйынов, центов, фыней).
  final int amountMinor;

  final Currency currency;

  bool get isZero => amountMinor == 0;

  bool get isNegative => amountMinor < 0;

  bool get isPositive => amountMinor > 0;

  Money operator +(Money other) {
    _requireSameCurrency(other);
    return Money(amountMinor + other.amountMinor, currency);
  }

  Money operator -(Money other) {
    _requireSameCurrency(other);
    return Money(amountMinor - other.amountMinor, currency);
  }

  Money operator -() => Money(-amountMinor, currency);

  /// Цена за штуку, умноженная на количество.
  Money times(int quantity) => Money(amountMinor * quantity, currency);

  /// Доля суммы в базисных пунктах: 1250 — это 12,5 %.
  ///
  /// Проценты задаём целыми базисными пунктами по той же причине, что и
  /// деньги: 12,5 % в `double` тоже неточны. Результат округляется до
  /// тыйына, половина — от нуля.
  Money percent(int basisPoints) => Money(
    mulDivRoundHalfAwayFromZero(amountMinor, basisPoints, _basisPointsInWhole),
    currency,
  );

  /// Сумма после скидки в процентах (в базисных пунктах, 0..10 000).
  ///
  /// Сначала считаем и округляем размер скидки, потом вычитаем его. Так
  /// «цена после скидки + скидка» всегда в точности равна исходной цене,
  /// и в чеке не появляется лишний тыйын.
  Money discountByPercent(int basisPoints) {
    RangeError.checkValueInInterval(
      basisPoints,
      0,
      _basisPointsInWhole,
      'basisPoints',
    );
    return this - percent(basisPoints);
  }

  /// Округляет до целых сомов (долларов, юаней), половина — от нуля.
  /// Нужно для цен на витрине: продавцы считают без тыйынов.
  Money roundToMajor() {
    final factor = currency.minorPerMajor;
    final major = mulDivRoundHalfAwayFromZero(amountMinor, 1, factor);
    return Money(major * factor, currency);
  }

  /// Пересчитывает сумму в другую валюту по явному курсу [rate].
  Money convert(FxRate rate) {
    if (rate.from != currency) {
      throw CurrencyMismatchError(rate.from, currency);
    }
    final converted = mulDivRoundHalfAwayFromZero(
      amountMinor,
      rate.micros * rate.to.minorPerMajor,
      FxRate.scale * currency.minorPerMajor,
    );
    return Money(converted, rate.to);
  }

  bool operator <(Money other) => compareTo(other) < 0;

  bool operator <=(Money other) => compareTo(other) <= 0;

  bool operator >(Money other) => compareTo(other) > 0;

  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  int compareTo(Money other) {
    _requireSameCurrency(other);
    return amountMinor.compareTo(other.amountMinor);
  }

  /// Сумма для человека: «67 990 сом», «1 250,50 $», «−500 сом».
  ///
  /// Разряды и сумма с валютой разделены неразрывными пробелами, чтобы
  /// «67 990 сом» не разорвалось переносом строки. Копейки показываем,
  /// только если они есть, или когда [alwaysShowMinor] равен `true`.
  String format({bool alwaysShowMinor = false}) {
    final abs = amountMinor.abs();
    final factor = currency.minorPerMajor;
    final buffer = StringBuffer();
    if (amountMinor < 0) buffer.write(_minusSign);
    buffer.write(_groupThousands(abs ~/ factor));
    final minor = abs % factor;
    if (currency.decimals > 0 && (minor != 0 || alwaysShowMinor)) {
      buffer
        ..write(_decimalSeparator)
        ..write(minor.toString().padLeft(currency.decimals, '0'));
    }
    buffer
      ..write(_nbsp)
      ..write(currency.symbol);
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.amountMinor == amountMinor &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(amountMinor, currency);

  /// Для логов и отладки. Для интерфейса — [format].
  @override
  String toString() => 'Money($amountMinor ${currency.code})';

  void _requireSameCurrency(Money other) {
    if (other.currency != currency) {
      throw CurrencyMismatchError(currency, other.currency);
    }
  }

  static const int _basisPointsInWhole = 10000;
  static const String _nbsp = ' ';
  static const String _minusSign = '−';
  static const String _decimalSeparator = ',';

  static String _groupThousands(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(_nbsp);
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
