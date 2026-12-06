import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/catalog/data/barcode_lookup.dart';
import 'package:ordo/features/catalog/data/powersync_catalog_repository.dart';
import 'package:ordo/features/catalog/domain/catalog_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'catalog_providers.g.dart';

@Riverpod(keepAlive: true)
CatalogRepository catalogRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return PowerSyncCatalogRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
}

@Riverpod(keepAlive: true)
BarcodeLookup barcodeLookup(Ref ref) =>
    BarcodeLookup.supabase(ref.watch(supabaseClientProvider));
