import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/sales/data/powersync_cart_store.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/domain/cart_store.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sale_providers.g.dart';

@Riverpod(keepAlive: true)
SaleRepository saleRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  final stock = ref.watch(stockRepositoryProvider);
  return PowerSyncSaleRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
    seesCosts: stock.watchSeesCosts,
  );
}

@Riverpod(keepAlive: true)
CartStore cartStore(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return PowerSyncCartStore(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
}

@Riverpod(keepAlive: true)
ShiftRepository shiftRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return PowerSyncShiftRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
}
