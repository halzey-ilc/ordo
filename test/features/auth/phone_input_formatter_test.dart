import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/auth/presentation/phone_input_formatter.dart';

void main() {
  String format(String input) => NationalPhoneFormatter()
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: input))
      .text;

  test('группирует номер как 555 12 34 56', () {
    expect(format('555123456'), '555 12 34 56');
    expect(format('5551'), '555 1');
  });

  test('убирает ведущий ноль и лишние цифры', () {
    expect(format('0555123456'), '555 12 34 56');
    expect(format('5551234567890'), '555 12 34 56');
  });

  test('пропускает только цифры', () {
    expect(format('555-12(34)56'), '555 12 34 56');
  });
}
