// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_look_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Оформление чатов. До чтения файла — обычное.

@ProviderFor(ChatLooksModel)
final chatLooksModelProvider = ChatLooksModelProvider._();

/// Оформление чатов. До чтения файла — обычное.
final class ChatLooksModelProvider
    extends $NotifierProvider<ChatLooksModel, ChatLooks> {
  /// Оформление чатов. До чтения файла — обычное.
  ChatLooksModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatLooksModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatLooksModelHash();

  @$internal
  @override
  ChatLooksModel create() => ChatLooksModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatLooks value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatLooks>(value),
    );
  }
}

String _$chatLooksModelHash() => r'b1f5272f09df30220877e297a977d24f61580b8b';

/// Оформление чатов. До чтения файла — обычное.

abstract class _$ChatLooksModel extends $Notifier<ChatLooks> {
  ChatLooks build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChatLooks, ChatLooks>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChatLooks, ChatLooks>,
              ChatLooks,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Недописанное по чатам: вышли из переписки — текст остался.

@ProviderFor(ChatDrafts)
final chatDraftsProvider = ChatDraftsProvider._();

/// Недописанное по чатам: вышли из переписки — текст остался.
final class ChatDraftsProvider
    extends $NotifierProvider<ChatDrafts, Map<String, String>> {
  /// Недописанное по чатам: вышли из переписки — текст остался.
  ChatDraftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatDraftsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatDraftsHash();

  @$internal
  @override
  ChatDrafts create() => ChatDrafts();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$chatDraftsHash() => r'1b95a6c15462ea577900c2dfbad926cd96849f82';

/// Недописанное по чатам: вышли из переписки — текст остался.

abstract class _$ChatDrafts extends $Notifier<Map<String, String>> {
  Map<String, String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, String>, Map<String, String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, String>, Map<String, String>>,
              Map<String, String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Свои быстрые ответы покупателям. `null` — ещё не меняли, экран
/// покажет готовые.

@ProviderFor(QuickReplies)
final quickRepliesProvider = QuickRepliesProvider._();

/// Свои быстрые ответы покупателям. `null` — ещё не меняли, экран
/// покажет готовые.
final class QuickRepliesProvider
    extends $NotifierProvider<QuickReplies, List<String>?> {
  /// Свои быстрые ответы покупателям. `null` — ещё не меняли, экран
  /// покажет готовые.
  QuickRepliesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quickRepliesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quickRepliesHash();

  @$internal
  @override
  QuickReplies create() => QuickReplies();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>?>(value),
    );
  }
}

String _$quickRepliesHash() => r'e26daf8dc9f44241e536b6fcdb579880c89977be';

/// Свои быстрые ответы покупателям. `null` — ещё не меняли, экран
/// покажет готовые.

abstract class _$QuickReplies extends $Notifier<List<String>?> {
  List<String>? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>?, List<String>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>?, List<String>?>,
              List<String>?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
