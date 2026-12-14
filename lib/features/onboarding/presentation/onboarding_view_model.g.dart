// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Регистрация магазина: ниша, затем магазин и точка. После успеха экран
/// сам не уходит: маршрутизатор увидит членство, когда оно придёт
/// синхронизацией, а [shopStartRequestProvider] подскажет, что открыть первым.

@ProviderFor(OnboardingViewModel)
final onboardingViewModelProvider = OnboardingViewModelProvider._();

/// Регистрация магазина: ниша, затем магазин и точка. После успеха экран
/// сам не уходит: маршрутизатор увидит членство, когда оно придёт
/// синхронизацией, а [shopStartRequestProvider] подскажет, что открыть первым.
final class OnboardingViewModelProvider
    extends $NotifierProvider<OnboardingViewModel, OnboardingState> {
  /// Регистрация магазина: ниша, затем магазин и точка. После успеха экран
  /// сам не уходит: маршрутизатор увидит членство, когда оно придёт
  /// синхронизацией, а [shopStartRequestProvider] подскажет, что открыть первым.
  OnboardingViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingViewModelHash();

  @$internal
  @override
  OnboardingViewModel create() => OnboardingViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingState>(value),
    );
  }
}

String _$onboardingViewModelHash() =>
    r'6fd9a3752670a99df02764a7eb280485c1fcc766';

/// Регистрация магазина: ниша, затем магазин и точка. После успеха экран
/// сам не уходит: маршрутизатор увидит членство, когда оно придёт
/// синхронизацией, а [shopStartRequestProvider] подскажет, что открыть первым.

abstract class _$OnboardingViewModel extends $Notifier<OnboardingState> {
  OnboardingState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OnboardingState, OnboardingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OnboardingState, OnboardingState>,
              OnboardingState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
