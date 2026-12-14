/// Публичный интерфейс модуля онбординга.
library;

export 'data/onboarding_providers.dart'
    show
        onboardingRepositoryProvider,
        sessionStatusProvider,
        welcomeRepositoryProvider,
        welcomeSeenProvider;
export 'domain/onboarding_repository.dart'
    show OnboardingRepository, SessionStatus;
export 'domain/welcome_repository.dart' show WelcomeRepository;
export 'presentation/account_gate.dart'
    show AccountReason, GuestInvite, accountGateOpenProvider, requireAccount;
export 'presentation/loading_screen.dart' show LoadingScreen;
export 'presentation/onboarding_screen.dart' show OnboardingScreen;
export 'presentation/shop_start.dart' show ShopStart, shopStartRequestProvider;
export 'presentation/welcome_screen.dart' show WelcomeScreen;
