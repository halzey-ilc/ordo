import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/stock/data/powersync_stock_ops_repository.dart';
import 'package:ordo/features/stock/data/powersync_stock_repository.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/domain/stock_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stock_providers.g.dart';

@Riverpod(keepAlive: true)
StockRepository stockRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  final repository = PowerSyncStockRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
  ref.onDispose(repository.dispose);
  return repository;
}

@Riverpod(keepAlive: true)
StockOpsRepository stockOpsRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return PowerSyncStockOpsRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
}
