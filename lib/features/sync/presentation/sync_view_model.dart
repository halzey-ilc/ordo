import 'package:ordo/features/sync/data/backend_providers.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_view_model.g.dart';

/// Состояние синхронизации для индикатора на экранах.
@riverpod
Stream<SyncState> syncState(Ref ref) =>
    ref.watch(syncStateRepositoryProvider).watch();
