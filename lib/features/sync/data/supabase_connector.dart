import 'dart:async';

import 'package:logging/logging.dart';
import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('sync.connector');

/// Связка PowerSync с Supabase: токен для скачивания берём из сессии
/// Supabase Auth, изменения отправляем через [CrudUploader].
final class SupabaseConnector implements Authenticator, MutationUploader {
  new(this._auth, this._uploader);

  final GoTrueClient _auth;
  final CrudUploader _uploader;
  Future<void>? _refresh;

  @override
  Future<String> resolveCredentials(Future<void> abortSignal) async {
    await _refresh;
    // Пустой токен — пользователь не вошёл; PowerSync ответит 401 и
    // подождёт следующего подключения.
    return _auth.currentSession?.accessToken ?? '';
  }

  @override
  void invalidateCredentials() {
    // Токен истёк, пока устройство было офлайн: обновляем сразу, не дожидаясь
    // планового обновления. Ошибка не фатальна, следующий запрос повторит.
    _refresh = _auth
        .refreshSession()
        .timeout(const Duration(seconds: 5))
        .then<void>(
          (_) {},
          onError: (Object error) =>
              _log.warning('Не удалось обновить сессию', error),
        );
  }

  @override
  Future<void> upload(
    PowerSyncDatabase database,
    Future<void> abortSignal,
  ) async {
    final transaction = await database.getNextCrudTransaction();
    if (transaction == null) return;
    await _uploader.upload(transaction);
  }
}
