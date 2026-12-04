import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';

Result<FxRate, FxRateFailure> _usdKgs(String s) =>
    FxRate.parse(s, from: Currency.usd, to: Currency.kgs);

void main() {
  group('FxRate.parse', () {
    test('запятая и точка как разделитель, пробелы по краям', () {
      expect(_usdKgs('87,45').valueOrNull?.micros, 87450000);
      expect(_usdKgs('87.45').valueOrNull?.micros, 87450000);
      expect(_usdKgs(' 12 ').valueOrNull?.micros, 12000000);
      expect(_usdKgs('0.000001').valueOrNull?.micros, 1);
      expect(_usdKgs('12.345678').valueOrNull?.micros, 12345678);
    });

    test('больше шести знаков после запятой', () {
      expect(_usdKgs('87.1234567').failureOrNull, isA<FxRateTooPrecise>());
    });

    test('не число', () {
      for (final input in [
        '',
        'abc',
        '87,4,5',
        '-5',
        '1e3',
        '.5',
        '5.',
        '8 7',
      ]) {
        expect(
          _usdKgs(input).failureOrNull,
          isA<FxRateInvalidFormat>(),
          reason: input,
        );
      }
    });

    test('ноль', () {
      expect(_usdKgs('0').failureOrNull, isA<FxRateNotPositive>());
      expect(_usdKgs('0,000').failureOrNull, isA<FxRateNotPositive>());
    });

    test('одна и та же валюта', () {
      final result = FxRate.parse('1', from: Currency.kgs, to: Currency.kgs);
      expect(result.failureOrNull, isA<FxRateSameCurrency>());
    });
  });

  group('конструктор', () {
    test('бросает на неверных данных из кода', () {
      expect(
        () => FxRate(from: Currency.usd, to: Currency.usd, micros: 1),
        throwsArgumentError,
      );
      expect(
        () => FxRate(from: Currency.usd, to: Currency.kgs, micros: 0),
        throwsArgumentError,
      );
    });

    test('равенство по валютам и курсу', () {
      expect(
        FxRate(from: Currency.usd, to: Currency.kgs, micros: 87450000),
        _usdKgs('87,45').valueOrNull,
      );
    });
  });
}
