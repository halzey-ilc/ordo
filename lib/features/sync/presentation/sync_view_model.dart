import 'package:ordo/features/sync/data/backend_providers.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_view_model.g.dart';

/// Состояние синхронизации для индикатора на экранах.
@riverpod
Stream<SyncState> syncState(Ref ref) =>
    ref.watch(syncStateRepositoryProvider).watch();

/// Сколько записей магазина лежит на телефоне.
@riverpod
Future<int> databaseSize(Ref ref) async {
  final db = ref.watch(powerSyncDatabaseProvider);
  final tables = ordoSchema.tables.where((t) => !t.localOnly && !t.insertOnly);
  final counts = [for (final t in tables) '(SELECT count(*) FROM ${t.name})'];
  final row = await db.get('SELECT ${counts.join(' + ')} AS n');
  return row['n']! as int;
}
