// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(onboardingRepository)
final onboardingRepositoryProvider = OnboardingRepositoryProvider._();

final class OnboardingRepositoryProvider
    extends
        $FunctionalProvider<
          OnboardingRepository,
          OnboardingRepository,
          OnboardingRepository
        >
    with $Provider<OnboardingRepository> {
  OnboardingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingRepositoryHash();

  @$internal
  @override
  $ProviderElement<OnboardingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OnboardingRepository create(Ref ref) {
    return onboardingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingRepository>(value),
    );
  }
}

String _$onboardingRepositoryHash() =>
    r'2134d640487553cd60fab5759a5853acd7b0a35f';

/// Гость, покупатель или магазин; меняется вместе со входом.

@ProviderFor(sessionStatus)
final sessionStatusProvider = SessionStatusProvider._();

/// Гость, покупатель или магазин; меняется вместе со входом.

final class SessionStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<SessionStatus>,
          SessionStatus,
          Stream<SessionStatus>
        >
    with $FutureModifier<SessionStatus>, $StreamProvider<SessionStatus> {
  /// Гость, покупатель или магазин; меняется вместе со входом.
  SessionStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionStatusHash();

  @$internal
  @override
  $StreamProviderElement<SessionStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SessionStatus> create(Ref ref) {
    return sessionStatus(ref);
  }
}

String _$sessionStatusHash() => r'f4ac36b196174c24a864148e01ee1de8d5920aac';

@ProviderFor(welcomeRepository)
final welcomeRepositoryProvider = WelcomeRepositoryProvider._();

final class WelcomeRepositoryProvider
    extends
        $FunctionalProvider<
          WelcomeRepository,
          WelcomeRepository,
          WelcomeRepository
        >
    with $Provider<WelcomeRepository> {
  WelcomeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'welcomeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$welcomeRepositoryHash();

  @$internal
  @override
  $ProviderElement<WelcomeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WelcomeRepository create(Ref ref) {
    return welcomeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WelcomeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WelcomeRepository>(value),
    );
  }
}

String _$welcomeRepositoryHash() => r'a12360b4e3cace471274a01a9712b63909a7cf01';

/// Приветствие уже видели. Пока не знаем — маршрутизатор ждёт: мелькнувший
/// Маркет перед приветствием выглядел бы ошибкой.

@ProviderFor(WelcomeSeen)
final welcomeSeenProvider = WelcomeSeenProvider._();

/// Приветствие уже видели. Пока не знаем — маршрутизатор ждёт: мелькнувший
/// Маркет перед приветствием выглядел бы ошибкой.
final class WelcomeSeenProvider
    extends $AsyncNotifierProvider<WelcomeSeen, bool> {
  /// Приветствие уже видели. Пока не знаем — маршрутизатор ждёт: мелькнувший
  /// Маркет перед приветствием выглядел бы ошибкой.
  WelcomeSeenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'welcomeSeenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$welcomeSeenHash();

  @$internal
  @override
  WelcomeSeen create() => WelcomeSeen();
}

String _$welcomeSeenHash() => r'82ab3ba496c3ab2c2d8bd657d11e2a7ee58fcd0a';

/// Приветствие уже видели. Пока не знаем — маршрутизатор ждёт: мелькнувший
/// Маркет перед приветствием выглядел бы ошибкой.

abstract class _$WelcomeSeen extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
