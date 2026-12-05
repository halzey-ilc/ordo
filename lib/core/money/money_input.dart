import 'package:ordo/core/money/money.dart';

/// Сумма, введённая целыми сомами; пробелы между разрядами допустимы.
/// `null` — ввод не число.
Money? parseSom(String input) {
  final digits = input.replaceAll(RegExp(r'\s'), '');
  if (!RegExp(r'^\d{1,9}$').hasMatch(digits)) return null;
  return Money.major(int.parse(digits), Currency.kgs);
}
