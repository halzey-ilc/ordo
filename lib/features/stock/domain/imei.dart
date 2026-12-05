import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// IMEI телефона: 15 цифр, последняя — контрольная (алгоритм Луна).
@immutable
final class Imei {
  const new _(this.value);

  /// Принимает IMEI с пробелами, дефисами и косыми, как он напечатан на
  /// коробке или показан в *#06#.
  static Result<Imei, ImeiFailure> parse(String input) {
    final digits = input.replaceAll(RegExp(r'[\s\-/]'), '');
    if (digits.isEmpty) return const Err(ImeiEmpty());
    if (!RegExp(r'^\d{15}$').hasMatch(digits)) {
      return const Err(ImeiWrongLength());
    }
    if (!_luhn(digits)) return const Err(ImeiBadChecksum());
    return Ok(Imei._(digits));
  }

  /// Ищет IMEI в тексте (OCR наклейки, строка штрихкода): первые 15 цифр
  /// подряд с верной контрольной цифрой.
  static Imei? find(String text) {
    for (final match in RegExp(r'(?<!\d)\d{15}(?!\d)').allMatches(text)) {
      if (Imei.parse(match.group(0)!) case Ok(:final value)) return value;
    }
    return null;
  }

  static bool _luhn(String digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      var d = digits.codeUnitAt(digits.length - 1 - i) - 0x30;
      if (i.isOdd) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
    }
    return sum % 10 == 0;
  }

  final String value;

  /// Как на коробке: «35 489012 418237 6».
  String get display =>
      '${value.substring(0, 2)} ${value.substring(2, 8)} '
      '${value.substring(8, 14)} ${value.substring(14)}';

  @override
  bool operator ==(Object other) => other is Imei && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

sealed class ImeiFailure extends Failure {
  const new();
}

final class ImeiEmpty extends ImeiFailure {
  const new();

  @override
  String get debugMessage => 'IMEI не введён';
}

final class ImeiWrongLength extends ImeiFailure {
  const new();

  @override
  String get debugMessage => 'В IMEI не 15 цифр';
}

final class ImeiBadChecksum extends ImeiFailure {
  const new();

  @override
  String get debugMessage => 'Неверная контрольная цифра IMEI';
}
