import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/profile/data/powersync_profile_repository.dart';
import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_providers.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  final auth = ref.watch(authRepositoryProvider);
  return PowerSyncProfileRepository(
    db: ref.watch(powerSyncDatabaseProvider),
    currentUserId: () => auth.currentUser?.id,
  );
}

/// Мой профиль; меняется вместе с вошедшим человеком.
@riverpod
Stream<Profile?> myProfile(Ref ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(profileRepositoryProvider).watchMine();
}
