import 'dart:convert';

/// Дата `YYYY-MM-DD` для колонок `date` и границ выборки.
String? sqlDate(DateTime? d) => d == null
    ? null
    : '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

/// Момент `YYYY-MM-DDTHH:MM:SS` в UTC для сравнения в SQL с [sqlMoment].
String sqlMomentValue(DateTime d) =>
    d.toUtc().toIso8601String().substring(0, 19);

/// Время в колонке, приведённое к виду [sqlMomentValue]: в базе бывают
/// записи и с «T», и с пробелом, а сравнивать строки можно только одинаковые.
/// Все времена в базе — UTC.
String sqlMoment(String column) => "substr(replace($column, ' ', 'T'), 1, 19)";

/// Время из базы в UTC; в базе бывают записи и с «T», и с пробелом.
DateTime? parseUtc(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

/// Дата без времени (`YYYY-MM-DD`): календарный день, а не момент.
///
/// Через [parseUtc] её нельзя: в Бишкеке полночь по UTC — ещё вчера, и
/// долг считался бы просроченным на день раньше.
DateTime? parseDay(Object? value) {
  final day = value is String ? DateTime.tryParse(value) : null;
  return day == null ? null : DateTime.utc(day.year, day.month, day.day);
}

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
