import 'package:ordo/features/auth/data/supabase_auth_repository.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// Учётная запись вошедшего: по ней находим его в команде.
@riverpod
String? currentUserId(Ref ref) =>
    ref.watch(authRepositoryProvider).currentUser?.id;

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    SupabaseAuthRepository(ref.watch(supabaseClientProvider).auth);
