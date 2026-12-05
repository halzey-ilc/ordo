import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/features/team/data/powersync_team_repository.dart';
import 'package:ordo/features/team/domain/team_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'team_providers.g.dart';

@Riverpod(keepAlive: true)
TeamRepository teamRepository(Ref ref) => PowerSyncTeamRepository.supabase(
  db: ref.watch(powerSyncDatabaseProvider),
  client: ref.watch(supabaseClientProvider),
);
