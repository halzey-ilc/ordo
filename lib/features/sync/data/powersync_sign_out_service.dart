import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sync/domain/sign_out.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class PowerSyncSignOutService implements SignOutService {
  const new(this._db, this._auth);

  final PowerSyncDatabase _db;
  final GoTrueClient _auth;

  @override
  Future<Result<void, SignOutBlocked>> signOut() async {
    final row = await _db.get('SELECT count(*) AS n FROM ps_crud');
    final pending = row['n']! as int;
    if (pending > 0) return Err(SignOutBlocked(pending));
    // Сначала база: если выход на сервере не удастся (нет сети), локальная
    // сессия всё равно завершится, а данные уже на сервере.
    await _db.disconnectAndClear();
    // Явно: выходим только на этом устройстве, другие сессии не трогаем.
    // ignore: avoid_redundant_argument_values
    await _auth.signOut(scope: SignOutScope.local);
    return const Ok(null);
  }
}
