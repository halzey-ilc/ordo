// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Создание магазина. После успеха экран сам не уходит: маршрутизатор
/// увидит членство, когда оно придёт синхронизацией.

@ProviderFor(OnboardingViewModel)
final onboardingViewModelProvider = OnboardingViewModelProvider._();

/// Создание магазина. После успеха экран сам не уходит: маршрутизатор
/// увидит членство, когда оно придёт синхронизацией.
final class OnboardingViewModelProvider
    extends $NotifierProvider<OnboardingViewModel, OnboardingState> {
  /// Создание магазина. После успеха экран сам не уходит: маршрутизатор
  /// увидит членство, когда оно придёт синхронизацией.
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
    r'4472a33c1302f7bbc7ada3d6951b97f3b4a26c6d';

/// Создание магазина. После успеха экран сам не уходит: маршрутизатор
/// увидит членство, когда оно придёт синхронизацией.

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
