import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';

/// Что за сообщение: текст или карточка от сервера.
enum MessageKind {
  text('text'),

  /// Карточка товара «для своих» в группе этажа.
  offer('offer'),

  /// Сделка между магазинами по карточке.
  deal('deal'),

  /// Фото из переписки, файл в закрытом хранилище чатов.
  photo('photo'),

  /// Голосовое.
  voice('voice'),

  /// Видео-кружок.
  video('video'),

  /// Документ: прайс, накладная.
  file('file'),

  /// Товар с ценой: снимок на момент отправки.
  item('item'),

  /// Счёт: за что и сколько.
  invoice('invoice'),

  /// Паспорт телефона по IMEI.
  passport('passport');

  new(this.code);

  final String code;

  static MessageKind fromCode(String? code) =>
      values.firstWhere((k) => k.code == code, orElse: () => text);
}

/// Отметка на сообщении: короткий ответ без лишней строки в группе.
/// Рисуем своими иконками.
enum ChatReaction {
  heart,
  like,
  done,
  fire,
  smile,
  question;

  /// `null` — отметка из новой версии приложения: не показываем.
  static ChatReaction? fromCode(String? code) => values.asNameMap()[code];
}

/// Человек, которого позвали в сообщении через «@».
@immutable
final class ChatMention {
  const new({required this.userId, required this.name});

  static ChatMention? fromMeta(Object? raw) => switch (raw) {
    {'id': final String id, 'name': final String name} => ChatMention(
      userId: id,
      name: name,
    ),
    _ => null,
  };

  final String userId;

  /// Как он назван в тексте, без «@».
  final String name;

  Map<String, Object?> toMeta() => {'id': userId, 'name': name};
}

/// Файл переписки: фото, голос, кружок или документ.
@immutable
final class ChatFile {
  const new({
    required this.path,
    this.name,
    this.size,
    this.duration,
    this.wave = const [],
  });

  static ChatFile? fromMeta(Map<String, Object?> meta) {
    final path = meta['path'];
    if (path is! String) return null;
    final ms = meta['ms'];
    return ChatFile(
      path: path,
      name: meta['name'] as String?,
      size: meta['size'] as int?,
      duration: ms is int ? Duration(milliseconds: ms) : null,
      wave: [
        if (meta['wave'] case final List<Object?> bars)
          for (final b in bars)
            if (b is int) b.clamp(0, 100),
      ],
    );
  }

  /// Путь в закрытом хранилище чатов.
  final String path;

  /// Название документа, как у отправителя.
  final String? name;
  final int? size;
  final Duration? duration;

  /// Громкость голосового по столбикам, от 0 до 100.
  final List<int> wave;

  Map<String, Object?> toMeta() => {
    'path': path,
    'name': ?name,
    'size': ?size,
    'ms': ?duration?.inMilliseconds,
    if (wave.isNotEmpty) 'wave': wave,
  };
}

/// Паспорт телефона, который показали собеседнику: снимок проверки.
@immutable
final class ChatPassport {
  const new({required this.title, required this.imei, required this.lines});

  static ChatPassport? fromMeta(Map<String, Object?> meta) {
    final title = meta['title'];
    final imei = meta['imei'];
    if (title is! String || imei is! String) return null;
    return ChatPassport(
      title: title,
      imei: imei,
      lines: [
        if (meta['lines'] case final List<Object?> lines)
          for (final l in lines)
            if (l is String) l,
      ],
    );
  }

  final String title;

  /// Замаскированный IMEI: полный номер чужому не показываем.
  final String imei;
  final List<String> lines;

  Map<String, Object?> toMeta() => {
    'title': title,
    'imei': imei,
    'lines': lines,
  };
}

/// Товар, который показали собеседнику. Это снимок: цена в каталоге потом
/// может измениться, а в переписке остаётся та, что назвали.
@immutable
final class ChatItem {
  const new({required this.title, required this.price, this.photoPath});

  /// `null` — сервер прислал карточку, которую эта версия не понимает.
  static ChatItem? fromMeta(Map<String, Object?> meta) {
    final title = meta['title'];
    final minor = meta['price_minor'];
    final currency = Currency.fromCode(meta['currency'] as String? ?? 'KGS');
    if (title is! String || minor is! int || currency == null) return null;
    return ChatItem(
      title: title,
      price: Money(minor, currency),
      photoPath: meta['photo_path'] as String?,
    );
  }

  final String title;
  final Money price;
  final String? photoPath;

  Map<String, Object?> toMeta() => {
    'title': title,
    'price_minor': price.amountMinor,
    'currency': price.currency.code,
    'photo_path': ?photoPath,
  };
}

/// Сообщение, на которое отвечают.
@immutable
final class ChatQuote {
  const new({
    required this.body,
    required this.mine,
    this.senderName,
    this.messageId,
  });

  /// К этому сообщению переходит касание цитаты.
  final String? messageId;
  final String body;
  final bool mine;

  /// `null` — покупатель или без имени.
  final String? senderName;
}

/// Сообщение в переписке.
@immutable
final class ChatMessage {
  const new({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.body,
    required this.createdAt,
    required this.mine,
    this.senderName,
    this.fromBuyer = false,
    this.kind = MessageKind.text,
    this.refId,
    this.quote,
    this.item,
    this.file,
    this.passport,
    this.caption,
    this.expiresAt,
    this.pending = false,
    this.senderAvatar,
    this.mentions = const [],
    this.reactions = const {},
    this.myReaction,
    this.edited = false,
    this.deleted = false,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String body;
  final DateTime createdAt;
  final bool mine;

  /// Имя автора на момент входа в чат. `null` — покупатель или без имени.
  final String? senderName;
  final bool fromBuyer;

  /// Фото автора: в группе стоит рядом с сообщением.
  final String? senderAvatar;
  final MessageKind kind;

  /// id карточки или сделки для [MessageKind.offer] и [MessageKind.deal].
  final String? refId;

  /// Цитата, если это ответ.
  final ChatQuote? quote;

  /// Карточка для [MessageKind.item] и [MessageKind.invoice].
  final ChatItem? item;

  /// Фото, голос, кружок или документ.
  final ChatFile? file;
  final ChatPassport? passport;
  final String? caption;

  /// Когда исчезнет в инкогнито-чате.
  final DateTime? expiresAt;

  /// Ещё не ушло на сервер: нет связи.
  final bool pending;

  /// Кого позвали в тексте.
  final List<ChatMention> mentions;

  /// Отметки и сколько людей их поставили.
  final Map<ChatReaction, int> reactions;
  final ChatReaction? myReaction;
  final bool edited;

  /// Автор или администратор удалил сообщение: от него остался след.
  final bool deleted;

  /// Сколько времени своё сообщение можно исправить или удалить.
  static const changeWindow = Duration(hours: 48);

  bool canEdit(DateTime now) =>
      canDelete(now) && kind == MessageKind.text && !pending;

  bool canDelete(DateTime now) =>
      mine && !deleted && now.difference(createdAt) < changeWindow;

  bool expired(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);
}
