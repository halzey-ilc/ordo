import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/fines/data/powersync_fine_repository.dart';
import 'package:ordo/features/fines/domain/fine_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fine_providers.g.dart';

@Riverpod(keepAlive: true)
FineRepository fineRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return PowerSyncFineRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
}
