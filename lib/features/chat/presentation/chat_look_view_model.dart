import 'dart:async';

import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_look_view_model.g.dart';

/// Оформление чатов. До чтения файла — обычное.
@Riverpod(keepAlive: true)
class ChatLooksModel extends _$ChatLooksModel {
  static const _name = 'look';

  @override
  ChatLooks build() {
    unawaited(_load());
    return const ChatLooks();
  }

  Future<void> _load() async {
    final saved = await ref.read(chatLocalStoreProvider).read(_name);
    if (saved is Map<String, Object?>) state = ChatLooks.fromJson(saved);
  }

  Future<void> put(ChatLook look, {String? chatId}) =>
      _save(state.put(look, chatId: chatId));

  Future<void> reset(String chatId) => _save(state.reset(chatId));

  Future<void> _save(ChatLooks looks) {
    state = looks;
    return ref.read(chatLocalStoreProvider).write(_name, looks.toJson());
  }
}

/// Недописанное по чатам: вышли из переписки — текст остался.
@Riverpod(keepAlive: true)
class ChatDrafts extends _$ChatDrafts {
  static const _name = 'drafts';

  @override
  Map<String, String> build() {
    unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    final saved = await ref.read(chatLocalStoreProvider).read(_name);
    if (saved is! Map<String, Object?>) return;
    state = {
      for (final MapEntry(:key, :value) in saved.entries)
        if (value is String) key: value,
      ...state,
    };
  }

  void put(String chatId, String text) {
    // Приложение закрывают вместе с открытым чатом.
    if (!ref.mounted) return;
    if ((state[chatId] ?? '') == text.trim()) return;
    final next = {...state}..remove(chatId);
    if (text.trim().isNotEmpty) next[chatId] = text.trim();
    state = next;
    unawaited(ref.read(chatLocalStoreProvider).write(_name, next));
  }
}

/// Свои быстрые ответы покупателям. `null` — ещё не меняли, экран
/// покажет готовые.
@Riverpod(keepAlive: true)
class QuickReplies extends _$QuickReplies {
  static const _name = 'replies';

  @override
  List<String>? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final saved = await ref.read(chatLocalStoreProvider).read(_name);
    if (saved is List<Object?>) state = [...saved.whereType<String>()];
  }

  Future<void> save(List<String> replies) {
    state = replies;
    return ref.read(chatLocalStoreProvider).write(_name, replies);
  }
}
