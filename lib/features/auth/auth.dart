/// Публичный интерфейс модуля входа для других модулей и `app`.
library;

export 'data/auth_providers.dart'
    show authRepositoryProvider, currentUserIdProvider;
export 'domain/auth_repository.dart' show AuthRepository, AuthUser;
export 'domain/phone_number.dart' show PhoneNumber;
export 'presentation/sign_in_screen.dart' show SignInScreen;
