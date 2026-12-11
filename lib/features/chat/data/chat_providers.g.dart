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
