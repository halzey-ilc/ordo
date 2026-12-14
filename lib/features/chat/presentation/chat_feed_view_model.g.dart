// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_feed_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Переписка частями: в группе на двести человек тысячи сообщений, и все
/// сразу держать на экране незачем.

@ProviderFor(ChatFeed)
final chatFeedProvider = ChatFeedFamily._();

/// Переписка частями: в группе на двести человек тысячи сообщений, и все
/// сразу держать на экране незачем.
final class ChatFeedProvider
    extends $NotifierProvider<ChatFeed, ChatFeedState> {
  /// Переписка частями: в группе на двести человек тысячи сообщений, и все
  /// сразу держать на экране незачем.
  ChatFeedProvider._({
    required ChatFeedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatFeedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatFeedHash();

  @override
  String toString() {
    return r'chatFeedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChatFeed create() => ChatFeed();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatFeedState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatFeedState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChatFeedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatFeedHash() => r'e9f509caf75b729f405fda6af9848fdf6d12001c';

/// Переписка частями: в группе на двести человек тысячи сообщений, и все
/// сразу держать на экране незачем.

final class ChatFeedFamily extends $Family
    with
        $ClassFamilyOverride<
          ChatFeed,
          ChatFeedState,
          ChatFeedState,
          ChatFeedState,
          String
        > {
  ChatFeedFamily._()
    : super(
        retry: null,
        name: r'chatFeedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Переписка частями: в группе на двести человек тысячи сообщений, и все
  /// сразу держать на экране незачем.

  ChatFeedProvider call(String chatId) =>
      ChatFeedProvider._(argument: chatId, from: this);

  @override
  String toString() => r'chatFeedProvider';
}

/// Переписка частями: в группе на двести человек тысячи сообщений, и все
/// сразу держать на экране незачем.

abstract class _$ChatFeed extends $Notifier<ChatFeedState> {
  late final _$args = ref.$arg as String;
  String get chatId => _$args;

  ChatFeedState build(String chatId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChatFeedState, ChatFeedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChatFeedState, ChatFeedState>,
              ChatFeedState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
