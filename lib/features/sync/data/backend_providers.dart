import 'package:ordo/features/sync/data/powersync_sign_out_service.dart';
import 'package:ordo/features/sync/data/powersync_sync_state_repository.dart';
import 'package:ordo/features/sync/domain/sign_out.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:powersync/powersync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'backend_providers.g.dart';

/// Клиент Supabase. Переопределяется в `main` после `Backend.open`.
@Riverpod(keepAlive: true)
SupabaseClient supabaseClient(Ref ref) =>
    throw UnimplementedError('supabaseClientProvider задаётся в main');

/// Локальная база PowerSync. Переопределяется в `main` после `Backend.open`.
@Riverpod(keepAlive: true)
PowerSyncDatabase powerSyncDatabase(Ref ref) =>
    throw UnimplementedError('powerSyncDatabaseProvider задаётся в main');

@Riverpod(keepAlive: true)
SyncStateRepository syncStateRepository(Ref ref) =>
    PowerSyncSyncStateRepository(ref.watch(powerSyncDatabaseProvider));

@Riverpod(keepAlive: true)
SignOutService signOutService(Ref ref) => PowerSyncSignOutService(
  ref.watch(powerSyncDatabaseProvider),
  ref.watch(supabaseClientProvider).auth,
);
