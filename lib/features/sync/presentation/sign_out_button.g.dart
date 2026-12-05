// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_out_button.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Выход с проверкой очереди. Возвращает число неотправленных изменений,
/// если выйти нельзя, иначе `null`.

@ProviderFor(SignOutViewModel)
final signOutViewModelProvider = SignOutViewModelProvider._();

/// Выход с проверкой очереди. Возвращает число неотправленных изменений,
/// если выйти нельзя, иначе `null`.
final class SignOutViewModelProvider
    extends $NotifierProvider<SignOutViewModel, bool> {
  /// Выход с проверкой очереди. Возвращает число неотправленных изменений,
  /// если выйти нельзя, иначе `null`.
  SignOutViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signOutViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signOutViewModelHash();

  @$internal
  @override
  SignOutViewModel create() => SignOutViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$signOutViewModelHash() => r'a5d2a93a419a13deaa618c0dca872a033fcb57ce';

/// Выход с проверкой очереди. Возвращает число неотправленных изменений,
/// если выйти нельзя, иначе `null`.

abstract class _$SignOutViewModel extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
