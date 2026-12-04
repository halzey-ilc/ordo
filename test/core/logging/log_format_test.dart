import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:ordo/core/logging/log_format.dart';

void main() {
  test('строка лога содержит время UTC, уровень, источник и текст', () {
    final record = LogRecord(Level.INFO, 'started', 'sync');
    final line = formatLogRecord(record);

    expect(line, contains(record.time.toUtc().toIso8601String()));
    expect(line, contains('INFO'));
    expect(line, contains('[sync]'));
    expect(line, endsWith('started'));
  });

  test('ошибка попадает в строку, пустое имя заменяется на root', () {
    final record = LogRecord(Level.SEVERE, 'failed', '', StateError('boom'));
    final line = formatLogRecord(record);

    expect(line, contains('[root]'));
    expect(line, contains('error: Bad state: boom'));
  });
}
