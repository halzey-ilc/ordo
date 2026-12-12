import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_attach_sheet.dart';
import 'package:ordo/features/chat/presentation/circle_recorder.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
import 'package:ordo/features/photos/photos.dart';

/// Отправка вложений: файл сначала ложится на телефон, сообщение уходит
/// из очереди. Без сети ничего не теряется.
final class ChatSending {
  const new(this._ref, this.chatId);

  final WidgetRef _ref;
  final String chatId;

  ChatRepository get _chats => _ref.read(chatRepositoryProvider);

  Future<void> voice(VoiceNote note) async {
    final chats = _chats;
    final path = await _ref
        .read(chatPhotoStoreProvider)
        .save(chatId, note.bytes, extension: 'm4a');
    await chats.sendFile(
      chatId,
      MessageKind.voice,
      ChatFile(path: path, duration: note.duration, wave: note.wave),
    );
  }

  Future<void> circle(CircleVideo video) async {
    final chats = _chats;
    final path = await _ref
        .read(chatPhotoStoreProvider)
        .save(chatId, video.bytes, extension: 'mp4');
    await chats.sendFile(
      chatId,
      MessageKind.video,
      ChatFile(path: path, duration: video.duration),
    );
  }

  /// Всё, кроме текста: его экран ставит в поле ввода.
  Future<void> attachment(ChatAttachment attachment) async {
    final chats = _chats;
    final store = _ref.read(chatPhotoStoreProvider);
    switch (attachment) {
      case AttachedText():
        return;
      case AttachedItem(:final item):
        await chats.sendItem(chatId, item);
      case AttachedInvoice(:final invoice):
        await chats.sendInvoice(chatId, invoice);
      case AttachedPassport(:final passport):
        await chats.sendPassport(chatId, passport);
      case AttachedFile(:final name, :final bytes):
        final path = await store.save(
          chatId,
          bytes,
          extension: name.split('.').last.toLowerCase(),
        );
        await chats.sendFile(
          chatId,
          MessageKind.file,
          ChatFile(path: path, name: name, size: bytes.length),
        );
      case AttachedPhotos(:final photos, :final caption):
        for (final (i, bytes) in photos.indexed) {
          final path = await store.save(chatId, bytes);
          await chats.sendFile(
            chatId,
            MessageKind.photo,
            ChatFile(path: path),
            caption: i == 0 ? caption : null,
          );
        }
    }
  }
}
