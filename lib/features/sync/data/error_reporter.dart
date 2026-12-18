import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

final _log = Logger('errors');

/// Отправка пачки ошибок на сервер (`report_client_errors`).
typedef ErrorSender = Future<void> Function(List<Map<String, Object?>> batch);

/// Ошибки с телефона — команде Ordo (аудит 18.12.2026).
///
/// Ошибка из журнала (уровень SEVERE и выше) сначала ложится в локальную
/// таблицу, а уходит пачкой, когда есть вход и сеть. Общую очередь
/// документов не трогает: неотправленная ошибка не должна мешать выйти из
/// аккаунта или ждать вместе с продажами.
final class ErrorReporter {
  new({
    required this._db,
    required this._send,
    required this._canSend,
    String Function()? newId,
  }) : _newId = newId ?? uuid.v4;

  final PowerSyncDatabase _db;
  final ErrorSender _send;
  final bool Function() _canSend;
  final String Function() _newId;

  /// Одна и та же ошибка за запуск записывается один раз: ошибка в сборке
  /// экрана повторяется на каждом кадре.
  final _seen = <String>{};
  StreamSubscription<LogRecord>? _subscription;
  Future<void>? _flushing;

  /// Не больше стольких разных ошибок за запуск.
  static const perLaunch = 30;

  /// Сколько ошибок держим на телефоне без сети; старые вытесняются.
  static const keep = 200;

  static const _batch = 50;

  static const appVersion =
      '${String.fromEnvironment('FLUTTER_BUILD_NAME')}+'
      '${String.fromEnvironment('FLUTTER_BUILD_NUMBER')}';

  /// Слушает журнал и отправляет то, что накопилось с прошлого запуска.
  void start() {
    _subscription ??= Logger.root.onRecord
        .where((r) => r.level >= Level.SEVERE && r.loggerName != _log.name)
        .listen((r) => unawaited(record(r)));
    unawaited(flush());
  }

  Future<void> dispose() async => await _subscription?.cancel();

  /// Кладёт ошибку в очередь на телефоне и пробует отправить.
  Future<void> record(LogRecord r) async {
    final key = '${r.loggerName}|${r.message}|${r.error}';
    if (_seen.length >= perLaunch || !_seen.add(key)) return;
    try {
      await _db.execute(
        'INSERT INTO $errorReportsTable (id, payload, seq) VALUES (?, ?, ?)',
        [_newId(), jsonEncode(_payload(r)), r.time.microsecondsSinceEpoch],
      );
      await _db.execute(
        'DELETE FROM $errorReportsTable WHERE id NOT IN '
        '(SELECT id FROM $errorReportsTable ORDER BY seq DESC LIMIT ?)',
        [keep],
      );
    } on Object catch (e) {
      // Не SEVERE: иначе ошибка записи ошибки пошла бы по кругу.
      _log.warning('Ошибку не удалось сохранить', e);
      return;
    }
    await flush();
  }

  Map<String, Object?> _payload(LogRecord r) => {
    'at': r.time.toUtc().toIso8601String(),
    'level': r.level.name,
    'logger': r.loggerName,
    'message': r.message,
    'error': r.error?.toString(),
    'stack': r.stackTrace?.toString(),
    'app_version': appVersion,
    'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
  };

  /// Отправляет накопленное. Без входа или сети ошибки ждут на телефоне.
  Future<void> flush() =>
      _flushing ??= _flush().whenComplete(() => _flushing = null);

  Future<void> _flush() async {
    while (_canSend()) {
      final rows = await _db.getAll(
        'SELECT id, payload FROM $errorReportsTable ORDER BY seq LIMIT ?',
        [_batch],
      );
      if (rows.isEmpty) return;
      final batch = [
        for (final row in rows)
          {
            ...jsonDecode(row['payload']! as String) as Map<String, Object?>,
            'id': row['id'],
          },
      ];
      try {
        await _send(batch);
      } on Object catch (e) {
        _log.info('Ошибки отправим позже', e);
        return;
      }
      await _db.execute(
        'DELETE FROM $errorReportsTable WHERE id IN '
        '(${List.filled(rows.length, '?').join(', ')})',
        [for (final row in rows) row['id']],
      );
      if (rows.length < _batch) return;
    }
  }
}
