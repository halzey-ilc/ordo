import 'dart:convert';

/// Дата `YYYY-MM-DD` для колонок `date` и границ выборки.
String? sqlDate(DateTime? d) => d == null
    ? null
    : '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

/// Время из базы в UTC; в базе бывают записи и с «T», и с пробелом.
DateTime? parseUtc(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

/// JSON-объект из текстовой колонки; битый или пустой — пустая карта.
Map<String, Object?> decodeJsonObject(Object? value) {
  if (value is! String || value.isEmpty) return const {};
  try {
    final decoded = jsonDecode(value);
    return decoded is Map<String, Object?> ? decoded : const {};
  } on FormatException {
    return const {};
  }
}
