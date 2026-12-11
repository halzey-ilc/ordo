import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/domain/chat.dart';

/// Карточка товара «для своих» в группе этажа.
@immutable
final class ChatOffer {
  const new({
    required this.id,
    required this.chatId,
    required this.title,
    required this.orgName,
    required this.locationName,
    required this.qty,
    required this.qtyLeft,
    required this.price,
    required this.ownShop,
  });

  final String id;
  final String chatId;

  /// «iPhone 15 Pro 256 ГБ, титан».
  final String title;

  /// Магазин и точка продавца: «Smart Point», «бутик 314».
  final String orgName;
  final String locationName;
  final int qty;
  final int qtyLeft;

  /// Цена за штуку для соседей по этажу.
  final Money price;

  /// Карточка моего магазина: забрать у себя нельзя.
  final bool ownShop;

  bool get soldOut => qtyLeft <= 0;
}

/// Сделка между магазинами по карточке: продавцу должны [amount].
@immutable
final class InterstoreDeal {
  const new({
    required this.id,
    required this.chatId,
    required this.title,
    required this.qty,
    required this.sellerName,
    required this.buyerName,
    required this.amount,
    required this.paid,
    required this.open,
    required this.createdAt,
    this.takerName,
  });

  final String id;
  final String chatId;
  final String title;
  final int qty;
  final String sellerName;
  final String buyerName;
  final Money amount;
  final Money paid;
  final bool open;
  final DateTime createdAt;

  /// Кто забрал: имя участника группы, если он есть на устройстве.
  final String? takerName;

  Money get left => amount - paid;
}

/// Новая группа этажа: чат и код входа.
typedef FloorInvite = ({String chatId, String code});

/// Группа этажа: карточки и сделки читаются из локальной базы, а создание
/// группы, карточки и сделка идут на сервер сразу. Сделка меняет остатки
/// двух магазинов, поэтому без сети её не провести.
abstract interface class FloorRepository {
  Future<Result<FloorInvite, ChatFailure>> createFloor(String title);

  /// Войти по коду; возвращает id чата.
  Future<Result<String, ChatFailure>> joinFloor(String code);

  /// Карточки чата по id.
  Stream<Map<String, ChatOffer>> watchOffers(String chatId);

  /// Сделки чата по id.
  Stream<Map<String, InterstoreDeal>> watchDeals(String chatId);

  /// Выложить товар со своей точки.
  Future<Result<String, ChatFailure>> postOffer({
    required String chatId,
    required String locationId,
    required String variantId,
    required int qty,
    required Money price,
  });

  /// Забрать [qty] штук на свою точку [locationId].
  Future<Result<String, ChatFailure>> takeOffer({
    required String offerId,
    required String locationId,
    required int qty,
  });

  /// Мой магазин должен другим магазинам: открытые сделки.
  Stream<List<InterstoreDeal>> watchPayables();
}
