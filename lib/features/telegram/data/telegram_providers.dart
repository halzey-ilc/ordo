import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/features/telegram/data/telegram_repository_impl.dart';
import 'package:ordo/features/telegram/domain/telegram.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'telegram_providers.g.dart';

@Riverpod(keepAlive: true)
TelegramRepository telegramRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  final supabase = ref.watch(supabaseClientProvider);
  return AppTelegramRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    rpc: (function, params) => supabase.rpc<Object?>(function, params: params),
    currentUserId: () => auth.currentUser?.id,
  );
}

@riverpod
Stream<bool> telegramConnected(Ref ref, String orgId) =>
    ref.watch(telegramRepositoryProvider).watchConnected(orgId);
