import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/chat/data/powersync_chat_repository.dart';
import 'package:ordo/features/chat/data/powersync_floor_repository.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_providers.g.dart';

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  final client = ref.watch(supabaseClientProvider);
  return PowerSyncChatRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    rpc: (function, params) => client.rpc<Object?>(function, params: params),
    currentUserId: () => auth.currentUser?.id,
  );
}

@Riverpod(keepAlive: true)
FloorRepository floorRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return PowerSyncFloorRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    rpc: (function, params) => client.rpc<Object?>(function, params: params),
  );
}
