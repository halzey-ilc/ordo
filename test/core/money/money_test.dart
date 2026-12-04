import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';

const _nbsp = ' ';

Money _som(int major) => Money.major(major, Currency.kgs);
Money _tyiyn(int minor) => Money(minor, Currency.kgs);

void main() {
  group('создание', () {
    test('major переводит в минимальные единицы', () {
      expect(_som(67990).amountMinor, 6799000);
      expect(Money.major(5, Currency.usd).amountMinor, 500);
    });

    test('zero и признаки знака', () {
      expect(const Money.zero(Currency.kgs).isZero, isTrue);
      expect(_tyiyn(-1).isNegative, isTrue);
      expect(_tyiyn(1).isPositive, isTrue);
    });

    test('Currency.fromCode', () {
      expect(Currency.fromCode('KGS'), Currency.kgs);
      expect(Currency.fromCode('USD'), Currency.usd);
      expect(Currency.fromCode('CNY'), Currency.cny);
      expect(Currency.fromCode('EUR'), isNull);
      expect(Currency.fromCode('kgs'), isNull);
    });
  });

  group('арифметика', () {
    test('сложение и вычитание в одной валюте точны', () {
      // Классическая ловушка double: 0.1 + 0.2 != 0.3.
      expect(_tyiyn(10) + _tyiyn(20), _tyiyn(30));
      expect(_som(100) - _tyiyn(1), _tyiyn(9999));
      expect(-_som(5), _tyiyn(-500));
    });

    test('разные валюты без курса не складываются и не сравниваются', () {
      final usd = Money.major(1, Currency.usd);
      expect(() => _som(1) + usd, throwsA(isA<CurrencyMismatchError>()));
      expect(() => _som(1) - usd, throwsA(isA<CurrencyMismatchError>()));
      expect(() => _som(1) < usd, throwsA(isA<CurrencyMismatchError>()));
    });

    test('умножение на количество', () {
      expect(_som(1500).times(3), _som(4500));
      expect(_som(1500).times(0), _som(0));
    });

    test('сумма списка, пустой список даёт ноль в нужной валюте', () {
      expect(
        Money.sum([_som(1), _som(2), _tyiyn(50)], Currency.kgs),
        _tyiyn(350),
      );
      expect(Money.sum(const [], Currency.usd), const Money.zero(Currency.usd));
      expect(
        () => Money.sum([Money.major(1, Currency.usd)], Currency.kgs),
        throwsA(isA<CurrencyMismatchError>()),
      );
    });

    test('сравнение', () {
      expect(_som(2) > _som(1), isTrue);
      expect(_som(1) >= _som(1), isTrue);
      expect(_som(1) < _som(2), isTrue);
      expect(_som(1) <= _tyiyn(99), isFalse);
      final sorted = [_som(3), _som(1), _som(2)]..sort();
      expect(sorted, [_som(1), _som(2), _som(3)]);
    });

    test('равенство учитывает валюту', () {
      expect(_som(1), _tyiyn(100));
      expect(_som(1), isNot(Money.major(1, Currency.usd)));
    });
  });

  group('проценты и скидки', () {
    test('скидка 7 % от 67 990 сом', () {
      expect(_som(67990).percent(700), _tyiyn(475930));
      expect(_som(67990).discountByPercent(700), _tyiyn(6323070));
    });

    test('половина тыйына округляется от нуля', () {
      expect(_tyiyn(5).percent(1000), _tyiyn(1)); // 0,5 -> 1
      expect(_tyiyn(4).percent(1000), _tyiyn(0)); // 0,4 -> 0
      expect(_tyiyn(15).percent(1000), _tyiyn(2)); // 1,5 -> 2
      expect(_tyiyn(-5).percent(1000), _tyiyn(-1)); // -0,5 -> -1
    });

    test('0 % и 100 %', () {
      expect(_som(500).discountByPercent(0), _som(500));
      expect(_som(500).discountByPercent(10000), _som(0));
    });

    test('процент вне 0..100 — ошибка программиста', () {
      expect(() => _som(1).discountByPercent(-1), throwsRangeError);
      expect(() => _som(1).discountByPercent(10001), throwsRangeError);
    });

    test('цена после скидки + скидка всегда равна исходной цене', () {
      for (var price = 1; price < 3000; price += 7) {
        for (final bp in [1, 333, 500, 1250, 3333, 6667, 9999]) {
          final original = _tyiyn(price);
          final discount = original.percent(bp);
          expect(original.discountByPercent(bp) + discount, original);
        }
      }
    });
  });

  group('округление до сомов', () {
    test('половина от нуля', () {
      expect(_tyiyn(6323070).roundToMajor(), _som(63231));
      expect(_tyiyn(10050).roundToMajor(), _som(101));
      expect(_tyiyn(10049).roundToMajor(), _som(100));
      expect(_tyiyn(-10050).roundToMajor(), _som(-101));
      expect(_som(7).roundToMajor(), _som(7));
    });
  });

  group('конвертация', () {
    final usdKgs = FxRate(
      from: Currency.usd,
      to: Currency.kgs,
      micros: 87450000,
    );

    test('1 000 долларов по 87,45', () {
      expect(Money.major(1000, Currency.usd).convert(usdKgs), _som(87450));
    });

    test('центы округляются до тыйына', () {
      // 0,01 $ * 87,45 = 0,8745 сом = 87,45 тыйына -> 87.
      expect(const Money(1, Currency.usd).convert(usdKgs), _tyiyn(87));
      final half = FxRate(
        from: Currency.usd,
        to: Currency.kgs,
        micros: 1500000,
      );
      expect(const Money(1, Currency.usd).convert(half), _tyiyn(2)); // 1,5 -> 2
    });

    test('курс не той валюты — ошибка', () {
      expect(
        () => _som(1).convert(usdKgs),
        throwsA(isA<CurrencyMismatchError>()),
      );
    });

    test('большие суммы не переполняются', () {
      final big = Money.major(10000000000, Currency.usd); // 10 млрд $
      expect(big.convert(usdKgs), _som(874500000000));
    });
  });

  group('форматирование', () {
    test('целые сомы с неразрывными пробелами', () {
      expect(_som(67990).format(), '67${_nbsp}990$_nbspсом');
      expect(_som(1000000).format(), '1${_nbsp}000${_nbsp}000$_nbspсом');
      expect(_som(999).format(), '999$_nbspсом');
      expect(_som(0).format(), '0$_nbspсом');
    });

    test('тыйыны показываются, только если есть', () {
      expect(_tyiyn(6799050).format(), '67${_nbsp}990,50$_nbspсом');
      expect(_tyiyn(5).format(), '0,05$_nbspсом');
      expect(_som(10).format(alwaysShowMinor: true), '10,00$_nbspсом');
    });

    test('минус — типографский знак', () {
      expect(_som(-1500).format(), '−1${_nbsp}500$_nbspсом');
      expect(_tyiyn(-50).format(), '−0,50$_nbspсом');
    });

    test('другие валюты', () {
      expect(
        const Money(125050, Currency.usd).format(),
        '1${_nbsp}250,50$_nbsp\$',
      );
      expect(Money.major(300, Currency.cny).format(), '300$_nbsp¥');
    });

    test('в строке нет обычных пробелов, перенос не разорвёт сумму', () {
      expect(_som(1234567).format(), isNot(contains(' ')));
    });

    test('toString для логов', () {
      expect(_som(1).toString(), 'Money(100 KGS)');
    });
  });
}
