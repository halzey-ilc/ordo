import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// Номер телефона Кыргызстана в формате E.164: `+996` и 9 цифр.
///
/// Продавцы вводят номер как привыкли: `0555 000 001`, `555000001`,
/// `+996 555 000 001`. Все варианты приводятся к одному виду, иначе один
/// человек получил бы два аккаунта.
@immutable
final class PhoneNumber {
  const new _(this.e164);

  static const countryCode = '996';

  /// Цифр после кода страны.
  static const nationalLength = 9;

  /// `+996555000001`.
  final String e164;

  /// Разбирает ввод пользователя. Пробелы, дефисы и скобки игнорируются.
  static Result<PhoneNumber, PhoneNumberFailure> parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return const Err(PhoneNumberEmpty());
    final digits = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
    final body = digits.startsWith('+') ? digits.substring(1) : digits;
    if (!RegExp(r'^\d+$').hasMatch(body)) {
      return Err(PhoneNumberInvalid(input));
    }
    final national = switch (body.length) {
      12 when body.startsWith(countryCode) => body.substring(3),
      10 when body.startsWith('0') => body.substring(1),
      nationalLength => body,
      _ => null,
    };
    if (national == null) return Err(PhoneNumberInvalid(input));
    return Ok(PhoneNumber._('+$countryCode$national'));
  }

  /// `+996 555 000 001` — для показа на экране.
  String get formatted {
    final n = e164.substring(4);
    return '+$countryCode ${n.substring(0, 3)} ${n.substring(3, 6)} '
        '${n.substring(6)}';
  }

  /// Номер из базы для показа; чужой формат оставляем как есть.
  static String display(String raw) => switch (parse(raw)) {
    Ok(:final value) => value.formatted,
    Err() => raw,
  };

  @override
  bool operator ==(Object other) => other is PhoneNumber && other.e164 == e164;

  @override
  int get hashCode => e164.hashCode;

  @override
  String toString() => 'PhoneNumber($e164)';
}

/// Почему ввод не стал номером телефона.
sealed class PhoneNumberFailure extends Failure {
  const new();
}

final class PhoneNumberEmpty extends PhoneNumberFailure {
  const new();

  @override
  String get debugMessage => 'Номер не введён';
}

final class PhoneNumberInvalid extends PhoneNumberFailure {
  const new(this.input);

  final String input;

  @override
  String get debugMessage => 'Не номер Кыргызстана: "$input"';
}
