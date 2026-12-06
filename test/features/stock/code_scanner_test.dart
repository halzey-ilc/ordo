import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';

void main() {
  test('мусор от камеры не считается кодом', () {
    expect(isPlausibleCode('!'), isFalse);
    expect(isPlausibleCode('---.'), isFalse);
    expect(isPlausibleCode('12'), isFalse);
    expect(isPlausibleCode('ab\u0001cd'), isFalse);
  });

  test('штрихкоды и QR проходят', () {
    expect(isPlausibleCode('4600123456789'), isTrue);
    expect(isPlausibleCode('12345670'), isTrue);
    expect(isPlausibleCode('https://ordo.kg/p/1'), isTrue);
  });
}
