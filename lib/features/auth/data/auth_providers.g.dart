// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(demoSignIn)
final demoSignInProvider = DemoSignInProvider._();

final class DemoSignInProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  DemoSignInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'demoSignInProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$demoSignInHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return demoSignIn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$demoSignInHash() => r'25189d211cb2b52e41b347abd6a414e8464ebeb0';

/// Какие кнопки показать. В рабочей сборке — только действующие: мёртвая
/// кнопка на первом экране стоит дороже, чем её отсутствие.

@ProviderFor(signInProviders)
final signInProvidersProvider = SignInProvidersProvider._();

/// Какие кнопки показать. В рабочей сборке — только действующие: мёртвая
/// кнопка на первом экране стоит дороже, чем её отсутствие.

final class SignInProvidersProvider
    extends
        $FunctionalProvider<
          List<SignInProvider>,
          List<SignInProvider>,
          List<SignInProvider>
        >
    with $Provider<List<SignInProvider>> {
  /// Какие кнопки показать. В рабочей сборке — только действующие: мёртвая
  /// кнопка на первом экране стоит дороже, чем её отсутствие.
  SignInProvidersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInProvidersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInProvidersHash();

  @$internal
  @override
  $ProviderElement<List<SignInProvider>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<SignInProvider> create(Ref ref) {
    return signInProviders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SignInProvider> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SignInProvider>>(value),
    );
  }
}

String _$signInProvidersHash() => r'a617dcae46a19f5bed24efbb48a529cd7173a2a1';

/// Вошедший и все изменения: вход из Маркета не перезапускает приложение.

@ProviderFor(currentUser)
final currentUserProvider = CurrentUserProvider._();

/// Вошедший и все изменения: вход из Маркета не перезапускает приложение.

final class CurrentUserProvider
    extends
        $FunctionalProvider<AsyncValue<AuthUser?>, AuthUser?, Stream<AuthUser?>>
    with $FutureModifier<AuthUser?>, $StreamProvider<AuthUser?> {
  /// Вошедший и все изменения: вход из Маркета не перезапускает приложение.
  CurrentUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserHash();

  @$internal
  @override
  $StreamProviderElement<AuthUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthUser?> create(Ref ref) {
    return currentUser(ref);
  }
}

String _$currentUserHash() => r'b039069de4bd5162c899ebac05f20ae53793a9ac';

/// Учётная запись вошедшего: по ней находим его в команде.

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

/// Учётная запись вошедшего: по ней находим его в команде.

final class CurrentUserIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Учётная запись вошедшего: по ней находим его в команде.
  CurrentUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserIdHash() => r'85d7749981a6da51d01e0da92b32a18340a8247b';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'2c0634164e1aed15170e5aab9c483ef023e75658';
