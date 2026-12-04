/// Вычисляет `value * numerator / denominator` с округлением половины от нуля.
///
/// Считаем через [BigInt], чтобы промежуточное произведение не переполнилось
/// (сумма в тыйынах умножается на курс с шестью знаками). Округление
/// «половина от нуля» — то, что ожидает продавец: 0,5 тыйына становится
/// целым тыйыном, а не исчезает, и для минуса правило симметрично.
int mulDivRoundHalfAwayFromZero(int value, int numerator, int denominator) {
  if (denominator <= 0) {
    throw ArgumentError.value(denominator, 'denominator', 'must be positive');
  }
  final product = BigInt.from(value) * BigInt.from(numerator);
  final negative = product.isNegative;
  final abs = product.abs();
  final divisor = BigInt.from(denominator);
  final quotient = abs ~/ divisor;
  final remainder = abs.remainder(divisor);
  final rounded = remainder * BigInt.two >= divisor
      ? quotient + BigInt.one
      : quotient;
  final result = negative ? -rounded : rounded;
  if (!result.isValidInt) {
    throw ArgumentError('Сумма выходит за пределы int: $result');
  }
  return result.toInt();
}
