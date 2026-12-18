import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/telegram/domain/telegram.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('telegram');

/// Вызов серверной функции; в тестах подменяется.
typedef TelegramRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// Статус читаем из локальной базы (настройка приходит синхронизацией),
/// подключение — онлайн: код для бота выдаёт сервер.
final class AppTelegramRepository implements TelegramRepository {
  new({required this._db, required this._rpc, required this._currentUserId});

  final PowerSyncDatabase _db;
  final TelegramRpc _rpc;
  final String? Function() _currentUserId;

  @override
  Stream<bool> watchConnected(String orgId) => _db
      .watch(
        '''
        SELECT telegram_chat_id FROM notification_settings
        WHERE org_id = ? AND user_id = ? AND telegram_chat_id IS NOT NULL
        LIMIT 1
        ''',
        parameters: [orgId, _currentUserId()],
      )
      .map((rows) => rows.isNotEmpty);

  @override
  Future<Result<Uri, TelegramFailure>> link(String orgId) =>
      _call('telegram_link', orgId, (data) => Uri.parse(data! as String));

  @override
  Future<Result<void, TelegramFailure>> unlink(String orgId) =>
      _call('telegram_unlink', orgId, (_) {});

  Future<Result<T, TelegramFailure>> _call<T>(
    String function,
    String orgId,
    T Function(Object? data) map,
  ) async {
    try {
      return Ok(map(await _rpc(function, {'p_org': orgId})));
    } on PostgrestException catch (e) {
      _log.info('$function: ${e.code} ${e.message}');
      return Err(mapError(e.code, e.message));
    } on Exception catch (e) {
      _log.info('$function: нет связи', e);
      return const Err(TelegramOffline());
    }
  }

  /// Ошибки из 0036_telegram.
  @visibleForTesting
  static TelegramFailure mapError(String? code, String message) =>
      switch ((code, message)) {
        (_, 'telegram_not_configured') => const TelegramNotConfigured(),
        ('42501', _) => const TelegramNotAllowed(),
        _ => const TelegramOffline(),
      };
}
