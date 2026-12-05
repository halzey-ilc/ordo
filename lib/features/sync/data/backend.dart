import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/sync/data/sync_session.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Подключения, открытые при старте: Supabase (вход и запись) и локальная
/// база PowerSync (чтение и офлайн-очередь).
final class Backend {
  const new _({
    required this.supabase,
    required this.db,
    required this.session,
  });

  /// Открывает локальную базу и запускает синхронизацию. Сеть не нужна:
  /// без неё приложение работает на локальных данных.
  static Future<Backend> open({
    required String supabaseUrl,
    required String supabasePublishableKey,
    required String powerSyncUrl,
  }) async {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
    final dir = await getApplicationSupportDirectory();
    final db = PowerSyncDatabase(
      schema: ordoSchema,
      path: p.join(dir.path, 'ordo.db'),
    );
    await db.initialize();

    final supabase = Supabase.instance.client;
    final session = SyncSession(
      db: db,
      supabase: supabase,
      powerSyncUrl: powerSyncUrl,
    )..start();
    return Backend._(supabase: supabase, db: db, session: session);
  }

  final SupabaseClient supabase;
  final PowerSyncDatabase db;
  final SyncSession session;
}
