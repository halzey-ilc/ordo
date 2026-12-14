import 'package:ordo/features/auth/data/supabase_auth_repository.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// Входы, подключённые на сервере. Включает владелец в `env/<имя>.json`,
/// когда завёл ключи (README, «Вход»).
const Set<SignInProvider> _ready = {
  if (bool.fromEnvironment('AUTH_TELEGRAM')) SignInProvider.telegram,
  if (bool.fromEnvironment('AUTH_GOOGLE')) SignInProvider.google,
};

/// Демо-вход: код показываем под номером, SMS не шлём. В рабочей сборке
/// невозможен, даже если флаг туда попал.
const bool _demo =
    bool.fromEnvironment('AUTH_DEMO') &&
    String.fromEnvironment('ORDO_ENV') != 'prod';

@riverpod
bool demoSignIn(Ref ref) => _demo;

/// Какие кнопки показать. В рабочей сборке — только действующие: мёртвая
/// кнопка на первом экране стоит дороже, чем её отсутствие.
@riverpod
List<SignInProvider> signInProviders(Ref ref) =>
    const String.fromEnvironment('ORDO_ENV') == 'prod'
    ? [..._ready]
    : SignInProvider.values;

/// Вошедший и все изменения: вход из Маркета не перезапускает приложение.
@riverpod
Stream<AuthUser?> currentUser(Ref ref) =>
    ref.watch(authRepositoryProvider).watchUser().distinct();

/// Учётная запись вошедшего: по ней находим его в команде.
@riverpod
String? currentUserId(Ref ref) {
  ref.watch(currentUserProvider);
  return ref.watch(authRepositoryProvider).currentUser?.id;
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthRepository(
    client.auth,
    // Пусто лишь в сборке без ключей: анализатор видит именно её.
    // ignore: avoid_redundant_argument_values
    ready: _ready,
    readDemoCode: _demo
        ? (phone) =>
              client.rpc<String?>('demo_code', params: {'p_phone': phone})
        : null,
  );
}
