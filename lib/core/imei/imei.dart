import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// IMEI телефона: 15 цифр с верной контрольной цифрой.
///
/// Неверный IMEI не может существовать как объект: конструктор закрыт,
/// создать [Imei] можно только через [parse], который всё проверяет.
/// Поэтому склад, касса и синхронизация могут доверять любому [Imei].
///
/// Почему алгоритм Луна: последняя цифра IMEI — контрольная, посчитанная
/// по Луну от первых 14. Проверка ловит любую одиночную ошибку в цифре и
/// почти все перестановки соседних цифр, то есть типичные опечатки при
/// ручном вводе и ошибки распознавания наклейки (OCR путает 8 и 3, 1 и 7).
@immutable
final class Imei {
  const new _(this.digits);

  /// Длина IMEI: 8 цифр TAC (модель) + 6 цифр серийного номера + 1 контрольная.
  static const int length = 15;

  static const int _tacLength = 8;

  /// Ровно 15 цифр, без пробелов и дефисов. Так IMEI хранится в базе.
  final String digits;

  /// TAC: первые 8 цифр, код производителя и модели. Не секрет.
  String get tac => digits.substring(0, _tacLength);

  /// Разбирает IMEI из ввода, сканера или OCR. Пробелы, табуляции и дефисы
  /// игнорируются: «35-209900-176148-1» и «35 209900 176148 1» дают один IMEI.
  static Result<Imei, ImeiFailure> parse(String input) {
    final cleaned = input.replaceAll(_separators, '');
    if (cleaned.isEmpty) return const Err(ImeiEmpty());
    if (!_digitsOnly.hasMatch(cleaned)) return Err(ImeiNotDigits(input));
    if (cleaned.length != length) {
      return Err(ImeiWrongLength(cleaned.length));
    }
    if (!hasValidCheckDigit(cleaned)) return Err(ImeiBadCheckDigit(cleaned));
    return Ok(Imei._(cleaned));
  }

  /// Проверяет контрольную цифру строки из 15 цифр по алгоритму Луна.
  ///
  /// Идём справа налево и удваиваем каждую вторую цифру (если вышло больше
  /// 9, вычитаем 9). Сумма всех цифр у верного номера делится на 10.
  static bool hasValidCheckDigit(String fifteenDigits) {
    if (fifteenDigits.length != length ||
        !_digitsOnly.hasMatch(fifteenDigits)) {
      return false;
    }
    var sum = 0;
    for (var i = 0; i < length; i++) {
      var digit = fifteenDigits.codeUnitAt(length - 1 - i) - _zeroCodeUnit;
      if (i.isOdd) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
    }
    return sum % 10 == 0;
  }

  /// Стандартная запись для людей: «35-209900-176148-1».
  String get formatted =>
      '${digits.substring(0, 2)}-${digits.substring(2, 8)}-'
      '${digits.substring(8, 14)}-${digits.substring(14)}';

  /// Маскированная запись для паспорта вещи: «35-209900-****48-*».
  ///
  /// TAC открыт: по нему покупатель видит, что это за модель. Из серийного
  /// номера видны две последние цифры, чтобы отличить два телефона одной
  /// модели. Контрольная цифра скрыта, иначе по ней проще подобрать номер:
  /// остаётся 10 000 вариантов, полный IMEI по паспорту не восстановить.
  String get masked =>
      '${digits.substring(0, 2)}-${digits.substring(2, 8)}-'
      '****${digits.substring(12, 14)}-*';

  @override
  bool operator ==(Object other) => other is Imei && other.digits == digits;

  @override
  int get hashCode => digits.hashCode;

  @override
  String toString() => 'Imei($digits)';

  static final RegExp _separators = RegExp(r'[\s-]');
  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');
  static const int _zeroCodeUnit = 0x30;
}

/// Почему строка не является IMEI. UI показывает свой текст на каждый случай.
sealed class ImeiFailure extends Failure {
  const new();
}

/// Пустой ввод.
final class ImeiEmpty extends ImeiFailure {
  const new();

  @override
  String get debugMessage => 'empty input';
}

/// Есть символы кроме цифр, пробелов и дефисов.
final class ImeiNotDigits extends ImeiFailure {
  const new(this.input);

  final String input;

  @override
  String get debugMessage => 'non-digit characters in "$input"';
}

/// Цифр не 15.
final class ImeiWrongLength extends ImeiFailure {
  const new(this.actualLength);

  final int actualLength;

  @override
  String get debugMessage =>
      'expected ${Imei.length} digits, got $actualLength';
}

/// 15 цифр, но контрольная цифра не сходится: опечатка или ошибка OCR.
final class ImeiBadCheckDigit extends ImeiFailure {
  const new(this.digits);

  final String digits;

  @override
  String get debugMessage => 'check digit mismatch in $digits';
}
