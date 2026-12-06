import 'package:ordo/core/money/money.dart';

/// Сумма, введённая целыми сомами; пробелы между разрядами допустимы.
/// `null` — ввод не число.
Money? parseSom(String input) {
  final digits = input.replaceAll(RegExp(r'\s'), '');
  if (!RegExp(r'^\d{1,9}$').hasMatch(digits)) return null;
  return Money.major(int.parse(digits), Currency.kgs);
}

/// Сумма в [currency]: сомы — целыми, доллары — с центами («720,50»).
/// `null` — ввод не число.
Money? parseAmount(String input, Currency currency) {
  if (currency == Currency.kgs) return parseSom(input);
  final text = input.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  final match = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  final cents = (match.group(2) ?? '').padRight(currency.decimals, '0');
  return Money(
    int.parse(match.group(1)!) * currency.minorPerMajor +
        (cents.isEmpty ? 0 : int.parse(cents)),
    currency,
  );
}
