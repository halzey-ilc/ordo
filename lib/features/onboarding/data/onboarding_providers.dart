import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/onboarding/data/supabase_onboarding_repository.dart';
import 'package:ordo/features/onboarding/domain/onboarding_repository.dart';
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
