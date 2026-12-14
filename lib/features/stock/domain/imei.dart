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

  /// Все IMEI в тексте наклейки или коробки, по порядку, без повторов.
  ///
  /// Текст из распознавания камерой: цифры бывают разбиты пробелами
  /// («35 489012 418237 6»), буквы похожи на цифры (O вместо 0, l вместо
  /// 1), два IMEI стоят в одной строке. Ложных срабатываний почти нет:
  /// у случайных 15 цифр контрольная цифра сходится в одном случае из 10,
  /// а штрихкоды EAN короче.
  static List<Imei> findAll(String text) {
    final found = <Imei>[];
    void add(String digits) {
      if (Imei.parse(digits) case Ok(:final value)
          when !found.contains(value)) {
        found.add(value);
      }
    }

    for (final raw in text.split('\n')) {
      // «IMEI 1:» и «IMEI2»: цифра подписи приклеилась бы к номеру.
      final line = raw.replaceAll(_label, ' ');
      // Похожие на цифры буквы — только рядом с цифрами: «IMEI» не трогаем.
      final fixed = line.replaceAllMapped(
        RegExp(r'(?<=[\dOoIl|SB])[OoIl|SB]|[OoIl|SB](?=[\dOoIl|SB]*\d)'),
        (m) => switch (m.group(0)) {
          'O' || 'o' => '0',
          'S' => '5',
          'B' => '8',
          _ => '1',
        },
      );
      // Как напечатано: отдельные 15 цифр.
      for (final m in RegExp(r'(?<!\d)\d{15}(?!\d)').allMatches(fixed)) {
        add(m.group(0)!);
      }
      // Разбитые пробелами и дефисами группы склеиваем. Два IMEI подряд в
      // одной строке дают 30 цифр — делим по 15.
      final joined = fixed.replaceAll(RegExp(r'(?<=\d)[ \-/.]{1,2}(?=\d)'), '');
      for (final m in RegExp(r'\d{15,}').allMatches(joined)) {
        final run = m.group(0)!;
        if (run.length % 15 != 0) continue;
        for (var i = 0; i < run.length; i += 15) {
          add(run.substring(i, i + 15));
        }
      }
    }
    return found;
  }

  static final _label = RegExp(
    r'[I1l|]ME[I1l|]\s*(?:/\s*MEID)?\s*(?:\(?[12]\)?(?=[\s:.)]))?\s*[:.]?',
    caseSensitive: false,
  );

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

/// Подтверждает IMEI из живой камеры: номер засчитывается, только если
/// его прочитали в [need] кадрах. Одна ошибка распознавания редко даёт
/// верную контрольную цифру дважды подряд одинаково, а настоящий номер
/// повторяется в каждом кадре.
final class ImeiStabilizer {
  new({this.need = 2});

  final int need;
  final _seen = <String, int>{};
  final _confirmed = <Imei>[];

  /// Подтверждённые по порядку появления.
  List<Imei> get confirmed => List.unmodifiable(_confirmed);

  /// Номера одного кадра. Возвращает `true`, если подтвердился новый.
  bool add(List<Imei> frame) {
    var added = false;
    for (final imei in frame) {
      final count = (_seen[imei.value] ?? 0) + 1;
      _seen[imei.value] = count;
      if (count == need) {
        _confirmed.add(imei);
        added = true;
      }
    }
    return added;
  }
}
