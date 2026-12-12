import 'dart:async';

import 'package:logging/logging.dart';
import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:ordo/features/sync/data/supabase_connector.dart';
import 'package:ordo/features/sync/data/supabase_remote_writer.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('sync.session');

/// Что делать с соединением после события входа.
enum SyncStep { connect, disconnect, stay }

/// Помнит, для кого соединение открыто.
///
/// Подключаемся по любому событию с сессией, а не только по входу: если токен
/// истёк, пока приложение было закрыто, первым приходит «токен обновлён».
/// Дальше обновления токена соединение не трогают: PowerSync сам запросит
/// новый через resolveCredentials.
final class SyncGate {
  String? _user;

  SyncStep next(AuthChangeEvent event, String? user) {
    if (event == AuthChangeEvent.signedOut) {
      _user = null;
      return SyncStep.disconnect;
    }
    if (user == null || user == _user) return SyncStep.stay;
    _user = user;
    return SyncStep.connect;
  }
}

/// Подключает PowerSync, когда пользователь вошёл, и отключает при выходе.
///
/// При выходе локальные данные не стираются: в очереди могут быть продажи,
/// которые ещё не ушли на сервер. Очистку с проверкой очереди добавим вместе
/// с экраном выхода.
final class SyncSession {
  new({
    required this._db,
    required this._supabase,
    required this._powerSyncUrl,
  });

  final PowerSyncDatabase _db;
  final SupabaseClient _supabase;
  final String _powerSyncUrl;
  StreamSubscription<AuthState>? _subscription;
  final _gate = SyncGate();

  void start() {
    _subscription ??= _supabase.auth.onAuthStateChange.listen(
      (state) => unawaited(_onAuthChanged(state)),
      onError: (Object e, StackTrace s) =>
          _log.severe('Ошибка потока авторизации', e, s),
    );
  }

  Future<void> _onAuthChanged(AuthState state) async {
    switch (_gate.next(state.event, state.session?.user.id)) {
      case SyncStep.stay:
        return;
      case SyncStep.disconnect:
        _log.info('Отключение от синхронизации');
        await _db.disconnect();
        return;
      case SyncStep.connect:
        _log.info('Подключение к синхронизации');
    }
    final connector = SupabaseConnector(
      _supabase.auth,
      CrudUploader(SupabaseRemoteWriter(_supabase), LocalRejectionStore(_db)),
    );
    await _db.connect(
      connector: ConnectRequest(
        endpoint: _powerSyncUrl,
        authenticator: connector,
        uploader: connector,
      ),
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
