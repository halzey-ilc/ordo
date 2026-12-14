import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/onboarding/data/supabase_onboarding_repository.dart';
import 'package:ordo/features/onboarding/data/welcome_store.dart';
import 'package:ordo/features/onboarding/domain/onboarding_repository.dart';
import 'package:ordo/features/onboarding/domain/welcome_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_providers.g.dart';

@Riverpod(keepAlive: true)
OnboardingRepository onboardingRepository(Ref ref) =>
    SupabaseOnboardingRepository(
      auth: ref.watch(authRepositoryProvider),
      db: ref.watch(powerSyncDatabaseProvider),
      client: ref.watch(supabaseClientProvider),
    );

/// Гость, покупатель или магазин; меняется вместе со входом.
@Riverpod(keepAlive: true)
Stream<SessionStatus> sessionStatus(Ref ref) =>
    ref.watch(onboardingRepositoryProvider).watchStatus();

@Riverpod(keepAlive: true)
WelcomeRepository welcomeRepository(Ref ref) => const WelcomeStore();

/// Приветствие уже видели. Пока не знаем — маршрутизатор ждёт: мелькнувший
/// Маркет перед приветствием выглядел бы ошибкой.
@Riverpod(keepAlive: true)
class WelcomeSeen extends _$WelcomeSeen {
  @override
  Future<bool> build() => ref.watch(welcomeRepositoryProvider).isSeen();

  Future<void> finish() async {
    state = const AsyncData(true);
    await ref.read(welcomeRepositoryProvider).markSeen();
  }
}
