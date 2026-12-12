import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_view_model.g.dart';

@riverpod
Stream<List<ChatSummary>> chats(Ref ref) =>
    ref.watch(chatRepositoryProvider).watchChats();

/// Счётчик у кнопки «Сообщения».
@riverpod
int chatUnread(Ref ref) => totalUnread(ref.watch(chatsProvider).value ?? []);

@riverpod
Stream<ChatSummary?> chat(Ref ref, String chatId) =>
    ref.watch(chatRepositoryProvider).watchChat(chatId);

@riverpod
Stream<List<ChatPerson>> chatPeople(Ref ref, String chatId) =>
    ref.watch(chatRepositoryProvider).watchPeople(chatId);

@riverpod
Stream<List<ChatMessage>> chatMessages(Ref ref, String chatId) =>
    ref.watch(chatRepositoryProvider).watchMessages(chatId);

/// Коллеги для нового чата: список с сервера, ошибка — ошибка провайдера.
@riverpod
Future<List<ChatContact>> chatContacts(Ref ref) async =>
    switch (await ref.watch(chatRepositoryProvider).contacts()) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };

@riverpod
Stream<Map<String, ChatOffer>> chatOffers(Ref ref, String chatId) =>
    ref.watch(floorRepositoryProvider).watchOffers(chatId);

@riverpod
Stream<Map<String, InterstoreDeal>> chatDeals(Ref ref, String chatId) =>
    ref.watch(floorRepositoryProvider).watchDeals(chatId);

/// «Мы должны» магазинам по сделкам группы этажа.
@riverpod
Stream<List<InterstoreDeal>> floorPayables(Ref ref) =>
    ref.watch(floorRepositoryProvider).watchPayables();

@riverpod
Future<int> broadcastCount(Ref ref, String orgId) async =>
    switch (await ref.watch(chatRepositoryProvider).broadcastCount(orgId)) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
