// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'telegram_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(telegramRepository)
final telegramRepositoryProvider = TelegramRepositoryProvider._();

final class TelegramRepositoryProvider
    extends
        $FunctionalProvider<
          TelegramRepository,
          TelegramRepository,
          TelegramRepository
        >
    with $Provider<TelegramRepository> {
  TelegramRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'telegramRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$telegramRepositoryHash();

  @$internal
  @override
  $ProviderElement<TelegramRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TelegramRepository create(Ref ref) {
    return telegramRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TelegramRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TelegramRepository>(value),
    );
  }
}

String _$telegramRepositoryHash() =>
    r'02a12e3b5c31c93d547d6e729c251833c8c8957f';

@ProviderFor(telegramConnected)
final telegramConnectedProvider = TelegramConnectedFamily._();

final class TelegramConnectedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  TelegramConnectedProvider._({
    required TelegramConnectedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'telegramConnectedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$telegramConnectedHash();

  @override
  String toString() {
    return r'telegramConnectedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as String;
    return telegramConnected(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TelegramConnectedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$telegramConnectedHash() => r'9c0a30cfb7f5cd66a96d9a9dde1a7757c06d0d6e';

final class TelegramConnectedFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, String> {
  TelegramConnectedFamily._()
    : super(
        retry: null,
        name: r'telegramConnectedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TelegramConnectedProvider call(String orgId) =>
      TelegramConnectedProvider._(argument: orgId, from: this);

  @override
  String toString() => r'telegramConnectedProvider';
}
