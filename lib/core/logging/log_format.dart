import 'package:logging/logging.dart';

/// Превращает запись лога в одну строку: время UTC, уровень, источник, текст.
///
/// Время в UTC, как и всё время в системе: так строки с разных устройств и
/// сервера можно сравнивать без пересчёта поясов.
String formatLogRecord(LogRecord record) {
  final buffer = StringBuffer()
    ..write(record.time.toUtc().toIso8601String())
    ..write(' ')
    ..write(record.level.name.padRight(7))
    ..write(' [')
    ..write(record.loggerName.isEmpty ? 'root' : record.loggerName)
    ..write('] ')
    ..write(record.message);
  if (record.error != null) {
    buffer
      ..write(' | error: ')
      ..write(record.error);
  }
  return buffer.toString();
}
