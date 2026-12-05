import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';

void main() {
  group('PhoneNumber.parse', () {
    test('все привычные записи дают один номер', () {
      for (final input in [
        '+996 555 000 001',
        '996555000001',
        '0555 000 001',
        '0 (555) 00-00-01',
        '555000001',
      ]) {
        expect(
          PhoneNumber.parse(input).valueOrNull?.e164,
          '+996555000001',
          reason: input,
        );
      }
    });

    test('пустой ввод', () {
      expect(PhoneNumber.parse('  ').failureOrNull, isA<PhoneNumberEmpty>());
    });

    test('не номер Кыргызстана', () {
      for (final input in [
        '+7 999 123 45 67',
        '55500000',
        'abc',
        '1555000001',
      ]) {
        expect(
          PhoneNumber.parse(input).failureOrNull,
          isA<PhoneNumberInvalid>(),
          reason: input,
        );
      }
    });
  });

  test('номер для экрана', () {
    expect(
      PhoneNumber.parse('0555000001').valueOrNull?.formatted,
      '+996 555 000 001',
    );
  });
}
