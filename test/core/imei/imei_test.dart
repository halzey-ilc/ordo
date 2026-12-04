import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/imei/imei.dart';

// Верные IMEI из открытых примеров, в том числе из описания стандарта.
const _valid = ['490154203237518', '356938035643809', '352099001761481'];

Imei _imei(String s) => Imei.parse(s).valueOrNull!;

void main() {
  group('Imei.parse: верные номера', () {
    for (final digits in _valid) {
      test('$digits принимается', () {
        expect(Imei.parse(digits).valueOrNull?.digits, digits);
      });
    }

    test('пробелы, дефисы и переносы строки игнорируются', () {
      for (final input in [
        '35-209900-176148-1',
        '35 209900 176148 1',
        ' 352099001761481\n',
        '35\t2099 00-1761481',
      ]) {
        expect(
          Imei.parse(input).valueOrNull?.digits,
          '352099001761481',
          reason: input,
        );
      }
    });
  });

  group('Imei.parse: ошибки', () {
    test('пустая строка и одни разделители', () {
      expect(Imei.parse('').failureOrNull, isA<ImeiEmpty>());
      expect(Imei.parse(' - - ').failureOrNull, isA<ImeiEmpty>());
    });

    test('буквы и посторонние символы', () {
      expect(Imei.parse('35209900176148O').failureOrNull, isA<ImeiNotDigits>());
      expect(
        Imei.parse('IMEI:352099001761481').failureOrNull,
        isA<ImeiNotDigits>(),
      );
      expect(
        Imei.parse('352099001761481.').failureOrNull,
        isA<ImeiNotDigits>(),
      );
    });

    test('не-ASCII цифры не принимаются', () {
      // Арабско-индийские цифры: RegExp \d их бы не пропустил, но проверяем явно.
      expect(Imei.parse('٣٥٢٠٩٩٠٠١٧٦١٤٨١').failureOrNull, isA<ImeiNotDigits>());
    });

    test('14 и 16 цифр', () {
      final short = Imei.parse('35209900176148').failureOrNull;
      expect(short, isA<ImeiWrongLength>());
      expect((short! as ImeiWrongLength).actualLength, 14);
      expect(
        Imei.parse('3520990017614810').failureOrNull,
        isA<ImeiWrongLength>(),
      );
    });

    test('неверная контрольная цифра', () {
      expect(
        Imei.parse('352099001761482').failureOrNull,
        isA<ImeiBadCheckDigit>(),
      );
      expect(
        Imei.parse('000000000000001').failureOrNull,
        isA<ImeiBadCheckDigit>(),
      );
    });

    test('любая замена одной цифры в верном IMEI ловится', () {
      for (final digits in _valid) {
        for (var pos = 0; pos < Imei.length; pos++) {
          for (var d = 0; d <= 9; d++) {
            final replacement = '$d';
            if (digits[pos] == replacement) continue;
            final broken = digits.replaceRange(pos, pos + 1, replacement);
            expect(Imei.parse(broken).isErr, isTrue, reason: broken);
          }
        }
      }
    });

    test('перестановка соседних разных цифр ловится (кроме пары 0 и 9)', () {
      for (final digits in _valid) {
        for (var pos = 0; pos < Imei.length - 1; pos++) {
          final a = digits[pos];
          final b = digits[pos + 1];
          // Луна не различает перестановку 09 <-> 90: известное ограничение.
          if (a == b || {a, b}.containsAll(['0', '9'])) continue;
          final swapped = digits.replaceRange(pos, pos + 2, '$b$a');
          expect(Imei.parse(swapped).isErr, isTrue, reason: swapped);
        }
      }
    });
  });

  group('hasValidCheckDigit', () {
    test('false для строки не из 15 цифр, без исключений', () {
      expect(Imei.hasValidCheckDigit(''), isFalse);
      expect(Imei.hasValidCheckDigit('49015420323751'), isFalse);
      expect(Imei.hasValidCheckDigit('49015420323751a'), isFalse);
    });

    test('нули проходят по Луну: длина и цифры важнее смысла', () {
      expect(Imei.hasValidCheckDigit('000000000000000'), isTrue);
    });
  });

  group('вывод', () {
    test('formatted: AA-BBBBBB-CCCCCC-D', () {
      expect(_imei('352099001761481').formatted, '35-209900-176148-1');
    });

    test('masked: виден TAC и две последние цифры серийного номера', () {
      final masked = _imei('352099001761481').masked;
      expect(masked, '35-209900-****48-*');
      expect(masked, isNot(contains('1761')));
    });

    test('tac — первые 8 цифр', () {
      expect(_imei('352099001761481').tac, '35209900');
    });
  });

  test('равенство по цифрам, независимо от записи ввода', () {
    expect(_imei('35-209900-176148-1'), _imei('352099001761481'));
    expect(
      _imei('352099001761481').hashCode,
      _imei('35 209900 176148 1').hashCode,
    );
    expect(_imei('352099001761481'), isNot(_imei('490154203237518')));
  });

  test('switch по ImeiFailure исчерпывающий', () {
    String describe(ImeiFailure f) => switch (f) {
      ImeiEmpty() => 'empty',
      ImeiNotDigits() => 'letters',
      ImeiWrongLength(:final actualLength) => 'length $actualLength',
      ImeiBadCheckDigit() => 'check',
    };
    expect(describe(Imei.parse('123').failureOrNull!), 'length 3');
  });
}
