/// Публичный интерфейс модуля входа для других модулей и `app`.
library;

export 'data/auth_providers.dart' show authRepositoryProvider;
export 'domain/auth_repository.dart' show AuthRepository, AuthUser;
export 'presentation/sign_in_screen.dart' show SignInScreen;
