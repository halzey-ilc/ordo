// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Вход в два шага на одном экране: номер, затем код. Либо одним касанием
/// через Telegram и Google. После успешного входа
/// экран не переходит сам: маршрутизатор видит нового пользователя и уводит
/// дальше.

@ProviderFor(SignInViewModel)
final signInViewModelProvider = SignInViewModelProvider._();

/// Вход в два шага на одном экране: номер, затем код. Либо одним касанием
/// через Telegram и Google. После успешного входа
/// экран не переходит сам: маршрутизатор видит нового пользователя и уводит
/// дальше.
final class SignInViewModelProvider
    extends $NotifierProvider<SignInViewModel, SignInState> {
  /// Вход в два шага на одном экране: номер, затем код. Либо одним касанием
  /// через Telegram и Google. После успешного входа
  /// экран не переходит сам: маршрутизатор видит нового пользователя и уводит
  /// дальше.
  SignInViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInViewModelHash();

  @$internal
  @override
  SignInViewModel create() => SignInViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInState>(value),
    );
  }
}

String _$signInViewModelHash() => r'0bcce154089b2ee8044f7492dee54de081bd93c3';

/// Вход в два шага на одном экране: номер, затем код. Либо одним касанием
/// через Telegram и Google. После успешного входа
/// экран не переходит сам: маршрутизатор видит нового пользователя и уводит
/// дальше.

abstract class _$SignInViewModel extends $Notifier<SignInState> {
  SignInState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SignInState, SignInState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignInState, SignInState>,
              SignInState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
