import 'dart:async';

import 'package:logging/logging.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/chat/data/file_chat_local_store.dart';
import 'package:ordo/features/chat/data/powersync_chat_repository.dart';
import 'package:ordo/features/chat/data/powersync_floor_repository.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_providers.g.dart';

final _log = Logger('chat');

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

@Riverpod(keepAlive: true)
ChatLocalStore chatLocalStore(Ref ref) => const FileChatLocalStore();

/// Стирает с телефона голосовые инкогнито, чьи сообщения исчезли, даже
/// если сам чат больше не открывали.
@Riverpod(keepAlive: true)
void incognitoSweep(Ref ref) {
  final chats = ref.watch(chatRepositoryProvider);
  final store = ref.watch(chatPhotoStoreProvider);
  var busy = false;
  Future<void> sweep() async {
    if (busy) return;
    busy = true;
    try {
      for (final MapEntry(:key, :value)
          in (await chats.incognitoFiles()).entries) {
        await store.forgetExcept(key, value);
      }
    } on Object catch (e, stack) {
      _log.warning('Голосовые инкогнито не стёрты', e, stack);
    } finally {
      busy = false;
    }
  }

  final timer = Timer.periodic(const Duration(minutes: 5), (_) => sweep());
  ref.onDispose(timer.cancel);
  unawaited(sweep());
}
