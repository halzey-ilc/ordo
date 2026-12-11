/// Публичный интерфейс модуля онбординга.
library;

export 'data/onboarding_providers.dart' show onboardingRepositoryProvider;
export 'domain/onboarding_repository.dart'
    show OnboardingRepository, SessionStatus;
export 'presentation/loading_screen.dart' show LoadingScreen;
export 'presentation/onboarding_screen.dart' show OnboardingScreen;
export 'presentation/shop_start.dart' show ShopStart, shopStartRequestProvider;
