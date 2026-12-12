import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';

/// Вид чата.
enum ChatKind {
  /// Личный чат двух коллег.
  direct('direct'),

  /// Группа коллег с названием.
  group('group'),

  /// Покупатель из Ordo Market пишет магазину.
  customer('customer'),

  /// Группа продавцов разных магазинов этажа: вход по коду, карточки
  /// товара «для своих» и сделки между магазинами (F-22).
  floor('floor');

  new(this.code);

  final String code;

  static ChatKind fromCode(String? code) =>
      values.firstWhere((k) => k.code == code, orElse: () => direct);
}

/// Чат в списке «Сообщения».
@immutable
final class ChatSummary {
  const new({
    required this.id,
    required this.kind,
    required this.unread,
    required this.iAmBuyer,
    this.title,
    this.otherNames = const [],
    this.lastMessage,
    this.lastMessageAt,
    this.lastFromMe = false,
    this.createdAt,
    this.inviteCode,
    this.orgId,
    this.orderId,
    this.ttl,
    this.lastSenderName,
    this.lastKind = MessageKind.text,
    this.readByOthersAt,
    this.otherPhone,
    this.otherUserId,
    this.hiddenAt,
    this.buyerName,
    this.photoPath,
    this.mineGroup = false,
  });

  final String id;
  final ChatKind kind;

  /// Магазин, которому пишет покупатель.
  final String? orgId;

  /// Бронь, с которой начался разговор.
  final String? orderId;

  /// Срок жизни сообщений. `null` — обычный чат, иначе инкогнито.
  final Duration? ttl;

  /// Автор последнего сообщения: в группе он стоит перед текстом.
  final String? lastSenderName;
  final MessageKind lastKind;

  /// До какого времени чат прочитал хотя бы один собеседник.
  final DateTime? readByOthersAt;

  /// Телефон коллеги в личном чате. Профили команды видит только
  /// руководитель, у продавца здесь `null`.
  final String? otherPhone;

  /// Когда я убрал чат из списка. Новое сообщение его возвращает.
  final DateTime? hiddenAt;

  /// Фото группы, собеседника или покупателя, который разрешил его показать.
  final String? photoPath;

  /// Группу создал я: могу убирать людей.
  final bool mineGroup;

  bool get isHidden =>
      hiddenAt != null && !(activityAt?.isAfter(hiddenAt!) ?? false);

  /// Собеседник в личном чате, покупатель в чате магазина.
  final String? otherUserId;

  /// Имя покупателя, если он разрешил его показывать.
  final String? buyerName;

  /// Код входа в группу этажа: им делятся с соседями по этажу.
  final String? inviteCode;

  /// Название группы или магазина (у чата покупателя).
  final String? title;

  /// Имена других участников. У покупателя имени нет — там `null`.
  final List<String?> otherNames;

  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool lastFromMe;
  final DateTime? createdAt;

  /// Непрочитанные сообщения других людей.
  final int unread;

  /// Я покупатель в этом чате: вижу магазин, а не продавцов поимённо.
  final bool iAmBuyer;

  bool get isIncognito => ttl != null;

  /// Прочитано ли моё сообщение, отправленное в [at].
  bool readAt(DateTime at) =>
      readByOthersAt != null && !readByOthersAt!.isBefore(at);

  /// Чат с покупателем глазами магазина.
  bool get isClient => kind == ChatKind.customer && !iAmBuyer;

  /// Как назвать чат в списке. `null` — покупатель без имени: экран
  /// подставит «Покупатель».
  String? get displayTitle => switch (kind) {
    ChatKind.group || ChatKind.floor => title,
    // Покупатель сам решает, видно ли магазину его имя.
    ChatKind.customer => iAmBuyer ? title : buyerName,
    ChatKind.direct => otherNames.nonNulls.firstOrNull,
  };

  /// Для сортировки: пустой чат — по времени создания.
  DateTime? get activityAt => lastMessageAt ?? createdAt;
}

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
  const new({required this.body, required this.mine, this.senderName});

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

  bool expired(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);
}

/// Коллега, с которым можно начать чат.
@immutable
final class ChatContact {
  const new({
    required this.userId,
    required this.role,
    required this.orgName,
    this.name,
    this.avatarPath,
  });

  final String userId;
  final String? name;

  /// owner, admin или seller.
  final String role;
  final String orgName;
  final String? avatarPath;
}

/// Участник чата на экране «О чате».
@immutable
final class ChatPerson {
  const new({
    required this.userId,
    required this.me,
    required this.isBuyer,
    required this.creator,
    this.name,
    this.avatarPath,
  });

  final String userId;
  final bool me;
  final bool isBuyer;

  /// Создал группу.
  final bool creator;
  final String? name;
  final String? avatarPath;
}

/// Фильтр списка «Сообщения».
enum ChatFilter {
  all,

  /// Личные с коллегами.
  direct,

  /// Смены, точки и этажи.
  groups,

  /// Покупатели из Market.
  clients,

  /// Чаты с исчезающими сообщениями.
  incognito;

  bool accepts(ChatSummary chat) => switch (this) {
    ChatFilter.all => true,
    ChatFilter.clients => chat.isClient,
    ChatFilter.direct => chat.kind == ChatKind.direct && !chat.isIncognito,
    ChatFilter.incognito => chat.isIncognito,
    ChatFilter.groups =>
      chat.kind == ChatKind.group || chat.kind == ChatKind.floor,
  };
}

/// Поиск по названию, людям и последнему сообщению. [title] — название, как
/// его видит человек.
bool chatMatches(ChatSummary chat, String title, String query) {
  final text = [
    title,
    ...chat.otherNames.nonNulls,
    ?chat.lastMessage,
  ].join(' ').toLowerCase();
  return query.toLowerCase().split(RegExp(r'\s+')).every(text.contains);
}

/// Сколько непрочитанных во всех чатах: счётчик у кнопки «Сообщения».
int totalUnread(Iterable<ChatSummary> chats) =>
    chats.fold(0, (sum, c) => sum + c.unread);

/// Ожидаемые ошибки чатов.
sealed class ChatFailure extends Failure implements Exception {
  const new();
}

/// Нет сети: создать чат или написать магазину можно только онлайн.
final class ChatOffline extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи с сервером';
}

/// Сервер не пустил: не коллега или чужой чат.
final class ChatNotAllowed extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Нет доступа';
}

/// Неверные данные: группа без названия, пустой состав.
final class ChatInvalid extends ChatFailure {
  const new(this.message);

  final String message;

  @override
  String get debugMessage => message;
}

/// Рассылка уже была за последние сутки.
final class ChatBroadcastTooOften extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Рассылка не чаще раза в сутки';
}

/// Ожидаемые ошибки сделки и карточки.
final class FloorRejected extends ChatFailure {
  const new(this.reason);

  final FloorRejection reason;

  @override
  String get debugMessage => reason.name;
}

/// Почему сервер не принял карточку или сделку.
enum FloorRejection {
  /// Столько нет на складе или в карточке уже разобрали.
  notInStock,

  /// Свою карточку не забирают.
  ownShop,

  /// Код группы не найден.
  unknownCode,

  /// Прочее: неверная цена, количество.
  invalid;

  static FloorRejection fromMessage(String message) => switch (message) {
    'offer_not_in_stock' || 'offer_not_enough' => notInStock,
    'offer_own_shop' => ownShop,
    'floor_code_unknown' => unknownCode,
    _ => invalid,
  };
}

/// Переписка. Сообщения пишутся в локальную базу и уходят через очередь
/// PowerSync, поэтому отправка работает без сети. Создание чата — онлайн.
abstract interface class ChatRepository {
  Stream<List<ChatSummary>> watchChats();

  /// Один чат: шапка экрана переписки. `null` — ещё не пришёл с сервера.
  Stream<ChatSummary?> watchChat(String chatId);

  /// Сообщения от старых к новым.
  Stream<List<ChatMessage>> watchMessages(String chatId);

  /// Отправить сообщение. Пустой текст не отправляется.
  /// [replyTo] — id сообщения, на которое отвечают.
  Future<void> send(String chatId, String body, {String? replyTo});

  /// Показать товар с ценой.
  Future<void> sendItem(String chatId, ChatItem item);

  /// Счёт: за что и сколько.
  Future<void> sendInvoice(String chatId, ChatItem invoice);

  Future<void> sendPassport(String chatId, ChatPassport passport);

  /// Отправить [file], уже сохранённый в хранилище чатов.
  Future<void> sendFile(
    String chatId,
    MessageKind kind,
    ChatFile file, {
    String? caption,
  });

  /// Убрать чат из списка до следующего сообщения.
  Future<void> hide(String chatId);

  /// Чаты инкогнито и файлы их живых сообщений. Остальные файлы этих
  /// чатов на телефоне больше не нужны.
  Future<Map<String, Set<String>>> incognitoFiles();

  /// Отмечает меня «в сети» и говорит, когда были [userIds]. Без сети —
  /// пусто.
  Future<Map<String, DateTime>> presence(List<String> userIds);

  /// Всё, что сейчас в чате, прочитано.
  Future<void> markRead(String chatId);

  Future<Result<List<ChatContact>, ChatFailure>> contacts();

  /// Личный чат ([title] = `null`, один участник) или группа. Возвращает
  /// id чата; личный чат с тем же человеком вернётся существующий.
  Future<Result<String, ChatFailure>> create({
    required List<String> memberIds,
    String? title,
    Duration? ttl,
  });

  /// Кто в чате: я первый, дальше по имени.
  Stream<List<ChatPerson>> watchPeople(String chatId);

  /// Название и фото группы. [photoPath] — файл в хранилище аватаров.
  Future<Result<void, ChatFailure>> updateGroup(
    String chatId, {
    String? title,
    String? photoPath,
  });

  Future<Result<void, ChatFailure>> addPeople(
    String chatId,
    List<String> userIds,
  );

  /// Убрать человека; `null` — выйти самому.
  Future<Result<void, ChatFailure>> removePerson(
    String chatId, {
    String? userId,
  });

  /// Сколько покупателей получит рассылку магазина.
  Future<Result<int, ChatFailure>> broadcastCount(String orgId);

  /// Рассылка всем покупателям магазина, не чаще раза в сутки. [id]
  /// создаёт экран: повтор после обрыва связи не отправит второй раз.
  Future<Result<int, ChatFailure>> broadcast({
    required String id,
    required String orgId,
    required String body,
  });

  /// Покупатель пишет магазину; [orderId] — бронь, о которой речь.
  Future<Result<String, ChatFailure>> openShopChat(
    String orgId, {
    String? orderId,
  });
}
