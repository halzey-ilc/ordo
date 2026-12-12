// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_presence.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Отмечает меня «в сети», пока приложение на экране.

@ProviderFor(presenceBeat)
final presenceBeatProvider = PresenceBeatProvider._();

/// Отмечает меня «в сети», пока приложение на экране.

final class PresenceBeatProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Отмечает меня «в сети», пока приложение на экране.
  PresenceBeatProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'presenceBeatProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$presenceBeatHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return presenceBeat(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$presenceBeatHash() => r'baab40ccdd883cb40feada374103ce6620475272';

/// Когда были люди. Ключ — id через запятую: список сравнивался бы по
/// ссылке, и каждый кадр начинал бы новый опрос.

@ProviderFor(chatPresence)
final chatPresenceProvider = ChatPresenceFamily._();

/// Когда были люди. Ключ — id через запятую: список сравнивался бы по
/// ссылке, и каждый кадр начинал бы новый опрос.

final class ChatPresenceProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, DateTime>>,
          Map<String, DateTime>,
          Stream<Map<String, DateTime>>
        >
    with
        $FutureModifier<Map<String, DateTime>>,
        $StreamProvider<Map<String, DateTime>> {
  /// Когда были люди. Ключ — id через запятую: список сравнивался бы по
  /// ссылке, и каждый кадр начинал бы новый опрос.
  ChatPresenceProvider._({
    required ChatPresenceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatPresenceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatPresenceHash();

  @override
  String toString() {
    return r'chatPresenceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, DateTime>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, DateTime>> create(Ref ref) {
    final argument = this.argument as String;
    return chatPresence(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatPresenceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatPresenceHash() => r'edb36015b40156a5404b313af99369dc1e41a132';

/// Когда были люди. Ключ — id через запятую: список сравнивался бы по
/// ссылке, и каждый кадр начинал бы новый опрос.

final class ChatPresenceFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, DateTime>>, String> {
  ChatPresenceFamily._()
    : super(
        retry: null,
        name: r'chatPresenceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Когда были люди. Ключ — id через запятую: список сравнивался бы по
  /// ссылке, и каждый кадр начинал бы новый опрос.

  ChatPresenceProvider call(String userIds) =>
      ChatPresenceProvider._(argument: userIds, from: this);

  @override
  String toString() => r'chatPresenceProvider';
}
