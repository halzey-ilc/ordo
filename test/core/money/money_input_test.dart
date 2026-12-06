import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';

void main() {
  test('сомы — целыми, доллары — с центами', () {
    expect(
      parseAmount('62 640', Currency.kgs),
      Money.major(62640, Currency.kgs),
    );
    expect(parseAmount('62,5', Currency.kgs), isNull);
    expect(parseAmount('720', Currency.usd), const Money(72000, Currency.usd));
    expect(
      parseAmount('720,5', Currency.usd),
      const Money(72050, Currency.usd),
    );
    expect(
      parseAmount('720.05', Currency.usd),
      const Money(72005, Currency.usd),
    );
    expect(parseAmount('720.055', Currency.usd), isNull);
    expect(parseAmount('', Currency.usd), isNull);
  });
}
