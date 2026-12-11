import 'package:flutter/services.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';

/// Номер после `+996` по группам: `555 12 34 56`.
///
/// Ведущий ноль отбрасываем: люди по привычке набирают `0555…`, а код
/// страны уже стоит перед полем.
class NationalPhoneFormatter extends TextInputFormatter {
  static const _groups = [3, 2, 2, 2];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.length > PhoneNumber.nationalLength) {
      digits = digits.substring(0, PhoneNumber.nationalLength);
    }
    final buffer = StringBuffer();
    var start = 0;
    for (final size in _groups) {
      if (start >= digits.length) break;
      if (start > 0) buffer.write(' ');
      final end = (start + size).clamp(0, digits.length);
      buffer.write(digits.substring(start, end));
      start = end;
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
