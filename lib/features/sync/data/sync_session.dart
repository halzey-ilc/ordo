import 'dart:async';

import 'package:logging/logging.dart';
import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:ordo/features/sync/data/supabase_connector.dart';
import 'package:ordo/features/sync/data/supabase_remote_writer.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('sync.session');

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

  void start() {
    _subscription ??= _supabase.auth.onAuthStateChange.listen(
      (state) => unawaited(_onAuthChanged(state)),
      onError: (Object e, StackTrace s) =>
          _log.severe('Ошибка потока авторизации', e, s),
    );
  }

  Future<void> _onAuthChanged(AuthState state) async {
    final event = state.event;
    if (event == AuthChangeEvent.signedOut) {
      _log.info('Отключение от синхронизации');
      await _db.disconnect();
      return;
    }
    // Обновление токена соединение не трогает: PowerSync сам запросит новый
    // через resolveCredentials.
    final isStart =
        event == AuthChangeEvent.initialSession ||
        event == AuthChangeEvent.signedIn;
    if (!isStart || state.session == null) return;

    _log.info('Подключение к синхронизации');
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
