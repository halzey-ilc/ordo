// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chatRepository)
final chatRepositoryProvider = ChatRepositoryProvider._();

final class ChatRepositoryProvider
    extends $FunctionalProvider<ChatRepository, ChatRepository, ChatRepository>
    with $Provider<ChatRepository> {
  ChatRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChatRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatRepository create(Ref ref) {
    return chatRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatRepository>(value),
    );
  }
}

String _$chatRepositoryHash() => r'5682c2290453b9c14bf2a53d18989120f46a8379';

@ProviderFor(floorRepository)
final floorRepositoryProvider = FloorRepositoryProvider._();

final class FloorRepositoryProvider
    extends
        $FunctionalProvider<FloorRepository, FloorRepository, FloorRepository>
    with $Provider<FloorRepository> {
  FloorRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'floorRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$floorRepositoryHash();

  @$internal
  @override
  $ProviderElement<FloorRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FloorRepository create(Ref ref) {
    return floorRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FloorRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FloorRepository>(value),
    );
  }
}

String _$floorRepositoryHash() => r'38bac4fae7e7d630a0ca270c0693b590e9d9a5d7';

@ProviderFor(chatLocalStore)
final chatLocalStoreProvider = ChatLocalStoreProvider._();

final class ChatLocalStoreProvider
    extends $FunctionalProvider<ChatLocalStore, ChatLocalStore, ChatLocalStore>
    with $Provider<ChatLocalStore> {
  ChatLocalStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatLocalStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatLocalStoreHash();

  @$internal
  @override
  $ProviderElement<ChatLocalStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChatLocalStore create(Ref ref) {
    return chatLocalStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatLocalStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatLocalStore>(value),
    );
  }
}

String _$chatLocalStoreHash() => r'fbdbb346ce9d6ea229d543f40c80046b411c4835';

/// Стирает с телефона голосовые инкогнито, чьи сообщения исчезли, даже
/// если сам чат больше не открывали.

@ProviderFor(incognitoSweep)
final incognitoSweepProvider = IncognitoSweepProvider._();

/// Стирает с телефона голосовые инкогнито, чьи сообщения исчезли, даже
/// если сам чат больше не открывали.

final class IncognitoSweepProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Стирает с телефона голосовые инкогнито, чьи сообщения исчезли, даже
  /// если сам чат больше не открывали.
  IncognitoSweepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incognitoSweepProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incognitoSweepHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return incognitoSweep(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$incognitoSweepHash() => r'c45789283f5994abc5d50ccc441bc71316eb532b';
