// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chats)
final chatsProvider = ChatsProvider._();

final class ChatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChatSummary>>,
          List<ChatSummary>,
          Stream<List<ChatSummary>>
        >
    with
        $FutureModifier<List<ChatSummary>>,
        $StreamProvider<List<ChatSummary>> {
  ChatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatsHash();

  @$internal
  @override
  $StreamProviderElement<List<ChatSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChatSummary>> create(Ref ref) {
    return chats(ref);
  }
}

String _$chatsHash() => r'217564adf5f02178c3519bd4f3e33dc741883e64';

/// Счётчик у кнопки «Сообщения».

@ProviderFor(chatUnread)
final chatUnreadProvider = ChatUnreadProvider._();

/// Счётчик у кнопки «Сообщения».

final class ChatUnreadProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Счётчик у кнопки «Сообщения».
  ChatUnreadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatUnreadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatUnreadHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return chatUnread(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$chatUnreadHash() => r'0831353bc94ac3f8d4986affe0de8b6e5282f508';

@ProviderFor(chat)
final chatProvider = ChatFamily._();

final class ChatProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChatSummary?>,
          ChatSummary?,
          Stream<ChatSummary?>
        >
    with $FutureModifier<ChatSummary?>, $StreamProvider<ChatSummary?> {
  ChatProvider._({
    required ChatFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatHash();

  @override
  String toString() {
    return r'chatProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ChatSummary?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ChatSummary?> create(Ref ref) {
    final argument = this.argument as String;
    return chat(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatHash() => r'ecb8f4a25cfb72b92614ce7ef1e8dddb1645a6a0';

final class ChatFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ChatSummary?>, String> {
  ChatFamily._()
    : super(
        retry: null,
        name: r'chatProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChatProvider call(String chatId) =>
      ChatProvider._(argument: chatId, from: this);

  @override
  String toString() => r'chatProvider';
}

@ProviderFor(chatPeople)
final chatPeopleProvider = ChatPeopleFamily._();

final class ChatPeopleProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChatPerson>>,
          List<ChatPerson>,
          Stream<List<ChatPerson>>
        >
    with $FutureModifier<List<ChatPerson>>, $StreamProvider<List<ChatPerson>> {
  ChatPeopleProvider._({
    required ChatPeopleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatPeopleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatPeopleHash();

  @override
  String toString() {
    return r'chatPeopleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChatPerson>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChatPerson>> create(Ref ref) {
    final argument = this.argument as String;
    return chatPeople(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatPeopleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatPeopleHash() => r'8c6a8d5c1474c818c926a466f6ce311bfeede524';

final class ChatPeopleFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ChatPerson>>, String> {
  ChatPeopleFamily._()
    : super(
        retry: null,
        name: r'chatPeopleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChatPeopleProvider call(String chatId) =>
      ChatPeopleProvider._(argument: chatId, from: this);

  @override
  String toString() => r'chatPeopleProvider';
}

/// Коллеги для нового чата: список с сервера, ошибка — ошибка провайдера.

@ProviderFor(chatContacts)
final chatContactsProvider = ChatContactsProvider._();

/// Коллеги для нового чата: список с сервера, ошибка — ошибка провайдера.

final class ChatContactsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChatContact>>,
          List<ChatContact>,
          FutureOr<List<ChatContact>>
        >
    with
        $FutureModifier<List<ChatContact>>,
        $FutureProvider<List<ChatContact>> {
  /// Коллеги для нового чата: список с сервера, ошибка — ошибка провайдера.
  ChatContactsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatContactsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatContactsHash();

  @$internal
  @override
  $FutureProviderElement<List<ChatContact>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChatContact>> create(Ref ref) {
    return chatContacts(ref);
  }
}

String _$chatContactsHash() => r'17b25ae69c0dd573bbf6a35deb071f32d53f80a1';

/// Человек по номеру; `null` — не нашли.

@ProviderFor(chatPerson)
final chatPersonProvider = ChatPersonFamily._();

/// Человек по номеру; `null` — не нашли.

final class ChatPersonProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChatContact?>,
          ChatContact?,
          FutureOr<ChatContact?>
        >
    with $FutureModifier<ChatContact?>, $FutureProvider<ChatContact?> {
  /// Человек по номеру; `null` — не нашли.
  ChatPersonProvider._({
    required ChatPersonFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatPersonProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatPersonHash();

  @override
  String toString() {
    return r'chatPersonProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChatContact?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChatContact?> create(Ref ref) {
    final argument = this.argument as String;
    return chatPerson(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatPersonProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatPersonHash() => r'de69afdbd97cae0985337e0fdc836a99eb2be01e';

/// Человек по номеру; `null` — не нашли.

final class ChatPersonFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChatContact?>, String> {
  ChatPersonFamily._()
    : super(
        retry: null,
        name: r'chatPersonProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Человек по номеру; `null` — не нашли.

  ChatPersonProvider call(String phone) =>
      ChatPersonProvider._(argument: phone, from: this);

  @override
  String toString() => r'chatPersonProvider';
}

@ProviderFor(chatOffers)
final chatOffersProvider = ChatOffersFamily._();

final class ChatOffersProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, ChatOffer>>,
          Map<String, ChatOffer>,
          Stream<Map<String, ChatOffer>>
        >
    with
        $FutureModifier<Map<String, ChatOffer>>,
        $StreamProvider<Map<String, ChatOffer>> {
  ChatOffersProvider._({
    required ChatOffersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatOffersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatOffersHash();

  @override
  String toString() {
    return r'chatOffersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, ChatOffer>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, ChatOffer>> create(Ref ref) {
    final argument = this.argument as String;
    return chatOffers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatOffersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatOffersHash() => r'9ea10d51b8a539f368fe2caec770518f9468bbd6';

final class ChatOffersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, ChatOffer>>, String> {
  ChatOffersFamily._()
    : super(
        retry: null,
        name: r'chatOffersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChatOffersProvider call(String chatId) =>
      ChatOffersProvider._(argument: chatId, from: this);

  @override
  String toString() => r'chatOffersProvider';
}

@ProviderFor(chatDeals)
final chatDealsProvider = ChatDealsFamily._();

final class ChatDealsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, InterstoreDeal>>,
          Map<String, InterstoreDeal>,
          Stream<Map<String, InterstoreDeal>>
        >
    with
        $FutureModifier<Map<String, InterstoreDeal>>,
        $StreamProvider<Map<String, InterstoreDeal>> {
  ChatDealsProvider._({
    required ChatDealsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatDealsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatDealsHash();

  @override
  String toString() {
    return r'chatDealsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, InterstoreDeal>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, InterstoreDeal>> create(Ref ref) {
    final argument = this.argument as String;
    return chatDeals(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatDealsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatDealsHash() => r'537341b41718aa836611aabfb5fc46627834cde6';

final class ChatDealsFamily extends $Family
    with
        $FunctionalFamilyOverride<Stream<Map<String, InterstoreDeal>>, String> {
  ChatDealsFamily._()
    : super(
        retry: null,
        name: r'chatDealsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ChatDealsProvider call(String chatId) =>
      ChatDealsProvider._(argument: chatId, from: this);

  @override
  String toString() => r'chatDealsProvider';
}

/// «Мы должны» магазинам по сделкам группы этажа.

@ProviderFor(floorPayables)
final floorPayablesProvider = FloorPayablesProvider._();

/// «Мы должны» магазинам по сделкам группы этажа.

final class FloorPayablesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InterstoreDeal>>,
          List<InterstoreDeal>,
          Stream<List<InterstoreDeal>>
        >
    with
        $FutureModifier<List<InterstoreDeal>>,
        $StreamProvider<List<InterstoreDeal>> {
  /// «Мы должны» магазинам по сделкам группы этажа.
  FloorPayablesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'floorPayablesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$floorPayablesHash();

  @$internal
  @override
  $StreamProviderElement<List<InterstoreDeal>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<InterstoreDeal>> create(Ref ref) {
    return floorPayables(ref);
  }
}

String _$floorPayablesHash() => r'd274145652644588fc4a0ee0fea0b7e70478c5df';

@ProviderFor(broadcastCount)
final broadcastCountProvider = BroadcastCountFamily._();

final class BroadcastCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  BroadcastCountProvider._({
    required BroadcastCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'broadcastCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$broadcastCountHash();

  @override
  String toString() {
    return r'broadcastCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    final argument = this.argument as String;
    return broadcastCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BroadcastCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$broadcastCountHash() => r'a889b33dd7c7c5dbe9e71cab104411a61dfd10d7';

final class BroadcastCountFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int>, String> {
  BroadcastCountFamily._()
    : super(
        retry: null,
        name: r'broadcastCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BroadcastCountProvider call(String orgId) =>
      BroadcastCountProvider._(argument: orgId, from: this);

  @override
  String toString() => r'broadcastCountProvider';
}

/// Люди, чей ник начинается с набранного.

@ProviderFor(chatNicknames)
final chatNicknamesProvider = ChatNicknamesFamily._();

/// Люди, чей ник начинается с набранного.

final class ChatNicknamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChatContact>>,
          List<ChatContact>,
          FutureOr<List<ChatContact>>
        >
    with
        $FutureModifier<List<ChatContact>>,
        $FutureProvider<List<ChatContact>> {
  /// Люди, чей ник начинается с набранного.
  ChatNicknamesProvider._({
    required ChatNicknamesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatNicknamesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatNicknamesHash();

  @override
  String toString() {
    return r'chatNicknamesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ChatContact>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChatContact>> create(Ref ref) {
    final argument = this.argument as String;
    return chatNicknames(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatNicknamesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatNicknamesHash() => r'69685f864d93397e5904b15a8dd741d15cc1b3a7';

/// Люди, чей ник начинается с набранного.

final class ChatNicknamesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ChatContact>>, String> {
  ChatNicknamesFamily._()
    : super(
        retry: null,
        name: r'chatNicknamesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Люди, чей ник начинается с набранного.

  ChatNicknamesProvider call(String nickname) =>
      ChatNicknamesProvider._(argument: nickname, from: this);

  @override
  String toString() => r'chatNicknamesProvider';
}
