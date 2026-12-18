import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:ordo/core/logging/log_format.dart';

final _log = Logger('app');

StreamSubscription<LogRecord>? _subscription;

/// Подключает корневой логгер и перехват необработанных ошибок.
///
/// Код фич пишет только в `Logger('<имя>')` из `package:logging` и не знает,
/// куда уходят записи. Ошибки команде Ordo отправляет `ErrorReporter`
/// (модуль синхронизации): он слушает тот же журнал.
void setupLogging({required bool verbose}) {
  Logger.root.level = verbose ? Level.ALL : Level.INFO;
  unawaited(_subscription?.cancel());
  _subscription = Logger.root.onRecord.listen(_emit);

  FlutterError.onError = (details) {
    _log.severe('Flutter error', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _log.severe('Uncaught error', error, stack);
    return true;
  };
}

void _emit(LogRecord record) {
  // В debug печатаем в консоль `flutter run`; developer.log виден в DevTools.
  if (kDebugMode) {
    debugPrint(formatLogRecord(record));
    if (record.stackTrace != null) debugPrint(record.stackTrace.toString());
  }
  developer.log(
    record.message,
    time: record.time,
    level: record.level.value,
    name: record.loggerName,
    error: record.error,
    stackTrace: record.stackTrace,
  );
}
