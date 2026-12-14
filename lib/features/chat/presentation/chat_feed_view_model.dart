import 'dart:async';

import 'package:meta/meta.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_feed_view_model.g.dart';

/// Загруженный конец переписки.
@immutable
final class ChatFeedState {
  const new({
    this.messages = const [],
    this.loaded = false,
    this.hasMore = false,
  });

  /// От старых к новым.
  final List<ChatMessage> messages;

  /// База уже ответила: пустой список значит «пусто», а не «ещё читаем».
  final bool loaded;

  /// Выше есть сообщения старше.
  final bool hasMore;
}

/// Переписка частями: в группе на двести человек тысячи сообщений, и все
/// сразу держать на экране незачем.
@riverpod
class ChatFeed extends _$ChatFeed {
  static const page = 60;

  StreamSubscription<List<ChatMessage>>? _messages;
  int _limit = page;

  @override
  ChatFeedState build(String chatId) {
    ref.onDispose(() => _messages?.cancel());
    _limit = page;
    _listen();
    return const ChatFeedState();
  }

  void _listen() {
    unawaited(_messages?.cancel());
    final limit = _limit;
    _messages = ref
        .watch(chatRepositoryProvider)
        .watchMessages(chatId, limit: limit)
        .listen(
          (messages) => state = ChatFeedState(
            messages: messages,
            loaded: true,
            hasMore: messages.length >= limit,
          ),
        );
  }

  /// Ещё страница старых сообщений.
  void more() {
    // Прошлая страница ещё не пришла: второй раз не просим.
    if (!state.hasMore || state.messages.length < _limit) return;
    _limit += page;
    _listen();
  }

  /// Загружает не меньше [count] последних сообщений.
  Future<void> ensure(int count) async {
    if (_limit >= count) return;
    _limit = count + page ~/ 2;
    final ready = Completer<void>();
    final stop = listenSelf((_, _) {
      if (!ready.isCompleted) ready.complete();
    });
    _listen();
    await ready.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    stop();
  }

  /// Загружает переписку до [messageId]. `false` — сообщения уже нет.
  Future<bool> reach(String messageId) async {
    if (state.messages.any((m) => m.id == messageId)) return true;
    final depth = await ref
        .read(chatRepositoryProvider)
        .depthOf(chatId, messageId);
    if (depth == 0) return false;
    await ensure(depth);
    return state.messages.any((m) => m.id == messageId);
  }
}
