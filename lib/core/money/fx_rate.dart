import 'package:meta/meta.dart';
import 'package:ordo/core/money/currency.dart';
import 'package:ordo/core/result/result.dart';

/// Курс обмена: сколько единиц [to] стоит одна единица [from].
///
/// Курс хранится целым числом в миллионных долях ([micros]), а не `double`:
/// иначе 87,45 превратится в 87,4499999 и пересчёт партии даст копеечные
/// расхождения. Шести знаков хватает для любых курсов, которые дают банки.
@immutable
final class FxRate {
  /// Бросает [ArgumentError] на неверных данных: сюда приходят уже
  /// проверенные значения из базы. Ввод пользователя разбирает [parse].
  new({required this.from, required this.to, required this.micros}) {
    if (from == to) {
      throw ArgumentError('Курс из валюты в неё же: ${from.code}');
    }
    if (micros <= 0) {
      throw ArgumentError.value(micros, 'micros', 'must be positive');
    }
  }

  /// Множитель для [micros]: 1 000 000 = курс 1,0.
  static const int scale = 1000000;

  static const int _maxFractionDigits = 6;

  final Currency from;
  final Currency to;

  /// Курс, умноженный на [scale]: 87,45 хранится как 87 450 000.
  final int micros;

  /// Разбирает курс, введённый человеком: «87,45», «87.45», « 12 ».
  static Result<FxRate, FxRateFailure> parse(
    String input, {
    required Currency from,
    required Currency to,
  }) {
    if (from == to) return Err(FxRateSameCurrency(from));
    final text = input.trim().replaceAll(',', '.');
    final match = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(text);
    if (match == null) return Err(FxRateInvalidFormat(input));
    final whole = match.group(1)!;
    final fraction = match.group(2) ?? '';
    if (fraction.length > _maxFractionDigits) {
      return Err(FxRateTooPrecise(input));
    }
    final digits = whole + fraction.padRight(_maxFractionDigits, '0');
    final micros = BigInt.parse(digits);
    if (micros == BigInt.zero) return const Err(FxRateNotPositive());
    if (!micros.isValidInt) return Err(FxRateInvalidFormat(input));
    return Ok(FxRate(from: from, to: to, micros: micros.toInt()));
  }

  @override
  bool operator ==(Object other) =>
      other is FxRate &&
      other.from == from &&
      other.to == to &&
      other.micros == micros;

  @override
  int get hashCode => Object.hash(from, to, micros);

  @override
  String toString() => 'FxRate(1 ${from.code} = $micros/$scale ${to.code})';
}

/// Почему введённый курс не принят.
sealed class FxRateFailure extends Failure {
  const new();
}

/// Не число: буквы, два разделителя, пусто.
final class FxRateInvalidFormat extends FxRateFailure {
  const new(this.input);

  final String input;

  @override
  String get debugMessage => 'invalid rate "$input"';
}

/// Нулевой курс.
final class FxRateNotPositive extends FxRateFailure {
  const new();

  @override
  String get debugMessage => 'rate must be positive';
}

/// Больше шести знаков после запятой.
final class FxRateTooPrecise extends FxRateFailure {
  const new(this.input);

  final String input;

  @override
  String get debugMessage => 'too many fraction digits in "$input"';
}

/// Курс из валюты в неё же.
final class FxRateSameCurrency extends FxRateFailure {
  const new(this.currency);

  final Currency currency;

  @override
  String get debugMessage => 'same currency ${currency.code}';
}
