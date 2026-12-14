import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';

Money moneyFrom(Object? minor, Object? currency) => Money(
  (minor as num?)?.toInt() ?? 0,
  Currency.fromCode(currency as String? ?? 'KGS') ?? Currency.kgs,
);

DateTime? dateFrom(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Товар в наличии в одной точке одного магазина.
@immutable
final class MarketOffer {
  const new({
    required this.variantId,
    required this.orgId,
    required this.shopName,
    required this.locationId,
    required this.locationName,
    required this.productName,
    required this.variantName,
    required this.isSerial,
    required this.price,
    required this.qty,
    this.locationAddress,
    this.brand,
    this.warrantyMonths,
    this.photoPath,
  });

  factory fromRow(Map<String, Object?> row) => MarketOffer(
    photoPath: row['photo_path'] as String?,
    variantId: row['variant_id']! as String,
    orgId: row['org_id']! as String,
    shopName: row['shop_name'] as String? ?? '',
    locationId: row['location_id']! as String,
    locationName: row['location_name'] as String? ?? '',
    locationAddress: row['location_address'] as String?,
    productName: row['product_name'] as String? ?? '',
    variantName: row['variant_name'] as String? ?? '',
    brand: row['brand'] as String?,
    isSerial: row['is_serial'] == true,
    price: moneyFrom(row['price_minor'], row['currency']),
    qty: (row['qty'] as num?)?.toInt() ?? 0,
    warrantyMonths: (row['warranty_months'] as num?)?.toInt(),
  );

  final String variantId;
  final String orgId;
  final String shopName;
  final String locationId;
  final String locationName;
  final String? locationAddress;
  final String productName;
  final String variantName;
  final String? brand;
  final bool isSerial;
  final Money price;
  final int qty;
  final int? warrantyMonths;

  /// Фото товара в хранилище. `null` — магазин фото не добавил.
  final String? photoPath;

  String get title =>
      variantName.isEmpty ? productName : '$productName · $variantName';

  /// Один и тот же товар в разных магазинах: каталоги у магазинов свои,
  /// поэтому сравниваем по названию.
  String get groupKey =>
      '${productName.trim().toLowerCase()}|${variantName.trim().toLowerCase()}';
}

/// Товар, сгруппированный по магазинам: «iPhone 15 — 9 магазинов».
@immutable
final class MarketProduct {
  const new({required this.offers});

  /// Предложения от дешёвого к дорогому.
  final List<MarketOffer> offers;

  MarketOffer get best => offers.first;

  /// Первое фото среди магазинов: у дешёвого предложения его может не быть.
  String? get photoPath => offers.map((o) => o.photoPath).nonNulls.firstOrNull;

  /// Фото всех магазинов без повторов.
  List<String> get photoPaths =>
      offers.map((o) => o.photoPath).nonNulls.toSet().toList();

  String get title => best.title;

  int get shops => offers.map((o) => o.orgId).toSet().length;

  int get qty => offers.fold(0, (sum, o) => sum + o.qty);

  /// Самая высокая цена среди магазинов: правая граница «74 900 – 79 500».
  Money get maxPrice => offers.last.price;

  /// Самая длинная гарантия среди магазинов, `null` — никто не указал.
  int? get warrantyMonths {
    final months = offers.map((o) => o.warrantyMonths).nonNulls;
    return months.isEmpty ? null : months.reduce((a, b) => a > b ? a : b);
  }

  /// Предложения в нужном порядке. Дешёвые первыми — как хранятся.
  List<MarketOffer> sorted(MarketSort sort) => switch (sort) {
    MarketSort.cheaper => offers,
    // При равном количестве дешёвый выше: сортировка устойчивая.
    MarketSort.inStock => [...offers]..sort((a, b) => b.qty.compareTo(a.qty)),
  };

  /// «Чаще всего ищут»: пока поисковой статистики нет, популярность —
  /// сколько магазинов держат товар; при равенстве — сколько штук.
  static List<MarketProduct> popular(List<MarketProduct> products) =>
      [...products]..sort((a, b) {
        // Телефоны вперёд: за ними приходят, стекло берут заодно.
        if (a.best.isSerial != b.best.isSerial) return a.best.isSerial ? -1 : 1;
        final byShops = b.shops.compareTo(a.shops);
        return byShops != 0 ? byShops : b.qty.compareTo(a.qty);
      });

  static List<MarketProduct> group(List<MarketOffer> offers) {
    final groups = <String, List<MarketOffer>>{};
    for (final offer in offers) {
      (groups[offer.groupKey] ??= []).add(offer);
    }
    return [
      for (final list in groups.values)
        MarketProduct(offers: list..sort((a, b) => a.price.compareTo(b.price))),
    ]..sort((a, b) => a.best.price.compareTo(b.best.price));
  }
}

/// Порядок магазинов на экране товара.
enum MarketSort {
  /// Дешёвые первыми.
  cheaper,

  /// Где больше штук: выбор цвета и шанс, что не раскупят до прихода.
  inStock,
}

enum OrderStatus {
  newOrder('new'),
  ready('ready'),
  completed('completed'),
  cancelled('cancelled');

  new(this.code);

  final String code;

  static OrderStatus fromCode(String? code) =>
      values.firstWhere((s) => s.code == code, orElse: () => newOrder);

  bool get isOpen => this == newOrder || this == ready;
}

/// Бронь покупателя.
@immutable
final class MarketOrder {
  const new({
    required this.id,
    required this.status,
    required this.code,
    required this.total,
    required this.createdAt,
    required this.shopName,
    required this.productName,
    required this.variantName,
    this.locationName,
    this.locationAddress,
    this.completedAt,
    this.warrantyMonths,
    this.imei,
    this.orgId,
  });

  factory fromRow(Map<String, Object?> row) => MarketOrder(
    orgId: row['org_id'] as String?,
    id: row['id']! as String,
    status: OrderStatus.fromCode(row['status'] as String?),
    code: row['code'] as String? ?? '',
    total: moneyFrom(row['total_minor'], row['currency']),
    createdAt: dateFrom(row['created_at']) ?? DateTime.now(),
    completedAt: dateFrom(row['completed_at']),
    shopName: row['shop_name'] as String? ?? '',
    locationName: row['location_name'] as String?,
    locationAddress: row['location_address'] as String?,
    productName: row['product_name'] as String? ?? '',
    variantName: row['variant_name'] as String? ?? '',
    warrantyMonths: (row['warranty_months'] as num?)?.toInt(),
    imei: row['imei'] as String?,
  );

  final String id;
  final OrderStatus status;
  final String code;
  final Money total;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String shopName;
  final String? locationName;
  final String? locationAddress;
  final String productName;
  final String variantName;
  final int? warrantyMonths;
  final String? imei;

  /// Магазин брони: написать ему. `null` — старый сервер без поля.
  final String? orgId;

  String get title =>
      variantName.isEmpty ? productName : '$productName · $variantName';

  DateTime? get warrantyUntil {
    final from = completedAt;
    final months = warrantyMonths;
    if (from == null || months == null || months == 0) return null;
    return DateTime(from.year, from.month + months, from.day);
  }
}

/// Вид запроса в Торг.
enum TorgKind {
  buy('buy'),
  tradeIn('trade_in');

  new(this.code);

  final String code;
}

/// Что понял Торг из фразы покупателя.
@immutable
final class TorgDraft {
  const new({
    required this.text,
    this.kind = TorgKind.buy,
    this.model,
    this.budget,
    this.when,
    this.tradeIn,
  });

  /// Разбор фразы вида «iPhone 15, до 62 тысяч, нужен сегодня. Свой 12-й
  /// отдам в зачёт».
  factory parse(String text) {
    final clean = text.trim();
    final lower = clean.toLowerCase();
    Money? budget;
    final budgetMatch = RegExp(r'до\s*(\d[\d\s]*)\s*(тыс\w*|к\b|000)?')
        .firstMatch(lower);
    if (budgetMatch != null) {
      final digits = budgetMatch.group(1)!.replaceAll(RegExp(r'\s'), '');
      var value = int.tryParse(digits) ?? 0;
      // «до 62 тысяч», «до 62к», «до 62» — тысячи; «до 62000» — как есть.
      if (budgetMatch.group(2) != null || value < 1000) value *= 1000;
      if (value > 0) budget = Money.major(value, Currency.kgs);
    }
    final when = lower.contains('сегодня')
        ? 'сегодня'
        : lower.contains('завтра')
        ? 'завтра'
        : null;
    String? tradeIn;
    final parts = clean.split(RegExp('[,.;]'));
    for (final part in parts) {
      final p = part.toLowerCase();
      if (p.contains('отдам') ||
          p.contains('зачёт') ||
          p.contains('зачет') ||
          p.contains('trade')) {
        tradeIn = part.trim();
      }
    }
    String? model;
    for (final part in parts) {
      final p = part.trim();
      final pl = p.toLowerCase();
      if (p.isEmpty || pl.startsWith('до ') || pl == tradeIn?.toLowerCase()) {
        continue;
      }
      final words = p
          .split(RegExp(r'\s+'))
          .where(
            (w) => !const {
              'хочу',
              'нужен',
              'нужна',
              'нужно',
              'ищу',
              'куплю',
              'сегодня',
              'завтра',
            }.contains(w.toLowerCase()),
          )
          .join(' ')
          .trim();
      if (words.isNotEmpty) {
        model = words;
        break;
      }
    }
    return TorgDraft(
      text: clean,
      model: model,
      budget: budget,
      when: when,
      tradeIn: tradeIn,
    );
  }

  final String text;
  final TorgKind kind;
  final String? model;
  final Money? budget;
  final String? when;
  final String? tradeIn;

  bool get isEmpty => text.isEmpty && (model == null || model!.isEmpty);
}

/// Запрос покупателя в Торге.
@immutable
final class TorgRequest {
  const new({
    required this.id,
    required this.text,
    required this.kind,
    required this.status,
    required this.createdAt,
    required this.offers,
    this.bestPrice,
  });

  factory fromRow(Map<String, Object?> row) => TorgRequest(
    id: row['id']! as String,
    text: row['text'] as String? ?? '',
    kind: row['kind'] == 'trade_in' ? TorgKind.tradeIn : TorgKind.buy,
    status: row['status'] as String? ?? 'open',
    createdAt: dateFrom(row['created_at']) ?? DateTime.now(),
    offers: (row['offers'] as num?)?.toInt() ?? 0,
    bestPrice: row['best_price_minor'] == null
        ? null
        : moneyFrom(row['best_price_minor'], 'KGS'),
  );

  final String id;
  final String text;
  final TorgKind kind;
  final String status;
  final DateTime createdAt;
  final int offers;
  final Money? bestPrice;
}

/// Предложение магазина в Торге.
@immutable
final class TorgOffer {
  const new({
    required this.id,
    required this.orgId,
    required this.shopName,
    required this.price,
    required this.byAgent,
    required this.status,
    this.locationId,
    this.locationName,
    this.variantId,
    this.productName,
    this.variantName,
    this.perk,
    this.buyerPrice,
    this.listPrice,
  });

  factory fromRow(Map<String, Object?> row) => TorgOffer(
    id: row['id']! as String,
    orgId: row['org_id']! as String,
    shopName: row['shop_name'] as String? ?? '',
    locationId: row['location_id'] as String?,
    locationName: row['location_name'] as String?,
    variantId: row['variant_id'] as String?,
    productName: row['product_name'] as String?,
    variantName: row['variant_name'] as String?,
    price: moneyFrom(row['price_minor'], row['currency']),
    perk: row['perk'] as String?,
    byAgent: row['by_agent'] == true,
    status: row['status'] as String? ?? 'offered',
    buyerPrice: row['buyer_price_minor'] == null
        ? null
        : moneyFrom(row['buyer_price_minor'], row['currency']),
    listPrice: row['list_price_minor'] == null
        ? null
        : moneyFrom(row['list_price_minor'], row['currency']),
  );

  final String id;
  final String orgId;
  final String shopName;
  final String? locationId;
  final String? locationName;
  final String? variantId;
  final String? productName;
  final String? variantName;
  final Money price;
  final String? perk;
  final bool byAgent;
  final String status;

  /// Покупатель попросил эту цену и ждёт ответа магазина.
  final Money? buyerPrice;

  /// Цена на ценнике магазина: от неё видно, сколько сторговали.
  final Money? listPrice;

  bool get waiting => status == 'countered' && buyerPrice != null;

  /// Скидка от ценника; `null` — скидки нет.
  Money? get saved => switch (listPrice) {
    final l? when l > price => l - price,
    _ => null,
  };

  String? get item => switch ((productName, variantName)) {
    (final p?, final v?) when v.isNotEmpty => '$p · $v',
    (final p?, _) => p,
    _ => null,
  };
}

/// Бронь глазами магазина.
@immutable
final class ShopOrder {
  const new({
    required this.id,
    required this.status,
    required this.code,
    required this.total,
    required this.createdAt,
    required this.productName,
    required this.variantName,
    required this.variantId,
    required this.isSerial,
    this.buyerPhone,
    this.locationId,
    this.locationName,
  });

  factory fromRow(Map<String, Object?> row) => ShopOrder(
    id: row['id']! as String,
    status: OrderStatus.fromCode(row['status'] as String?),
    code: row['code'] as String? ?? '',
    total: moneyFrom(row['total_minor'], row['currency']),
    createdAt: dateFrom(row['created_at']) ?? DateTime.now(),
    buyerPhone: row['buyer_phone'] as String?,
    locationId: row['location_id'] as String?,
    locationName: row['location_name'] as String?,
    variantId: row['variant_id']! as String,
    productName: row['product_name'] as String? ?? '',
    variantName: row['variant_name'] as String? ?? '',
    isSerial: row['is_serial'] == true,
  );

  final String id;
  final OrderStatus status;
  final String code;
  final Money total;
  final DateTime createdAt;
  final String? buyerPhone;
  final String? locationId;
  final String? locationName;
  final String variantId;
  final String productName;
  final String variantName;
  final bool isSerial;

  String get title =>
      variantName.isEmpty ? productName : '$productName · $variantName';
}

/// Запрос Торга глазами магазина.
@immutable
final class ShopRequest {
  const new({
    required this.id,
    required this.text,
    required this.kind,
    required this.createdAt,
    required this.status,
    this.model,
    this.target,
    this.myPrice,
    this.myStatus,
    this.bestPrice,
    this.myByAgent = false,
    this.myPerk,
    this.myProduct,
    this.buyerPrice,
    this.variantId,
    this.locationId,
    this.salePrice,
    this.minPrice,
  });

  factory fromRow(Map<String, Object?> row) {
    final query = row['query'];
    final product = row['my_product'] as String?;
    Money? money(String key) =>
        row[key] == null ? null : moneyFrom(row[key], 'KGS');
    return ShopRequest(
      id: row['id']! as String,
      text: row['text'] as String? ?? '',
      kind: row['kind'] == 'trade_in' ? TorgKind.tradeIn : TorgKind.buy,
      model: query is Map ? query['model'] as String? : null,
      createdAt: dateFrom(row['created_at']) ?? DateTime.now(),
      status: row['status'] as String? ?? 'open',
      target: money('target_price_minor'),
      myPrice: money('my_price_minor'),
      myStatus: row['my_status'] as String?,
      bestPrice: money('best_price_minor'),
      myByAgent: row['my_by_agent'] == true,
      myPerk: row['my_perk'] as String?,
      myProduct: product == null || product.isEmpty ? null : product,
      buyerPrice: money('buyer_price_minor'),
      variantId: row['variant_id'] as String?,
      locationId: row['location_id'] as String?,
      salePrice: money('sale_price_minor'),
      minPrice: money('min_price_minor'),
    );
  }

  /// Сколько длится живой раунд торга у покупателя.
  static const roundLength = Duration(seconds: 60);

  final String id;
  final String text;
  final TorgKind kind;
  final String? model;
  final DateTime createdAt;
  final String status;
  final Money? target;
  final Money? myPrice;
  final String? myStatus;
  final Money? bestPrice;

  /// Нашу цену поставил агент, а не человек.
  final bool myByAgent;

  /// Подарок к нашей цене: «чехол, стекло».
  final String? myPerk;

  /// Что мы предложили: «iPhone 15 Pro 256 ГБ».
  final String? myProduct;

  /// Покупатель просит нас отдать за столько и ждёт ответа.
  final Money? buyerPrice;

  /// Товар с нашей полки: предложенный или подходящий под запрос.
  final String? variantId;
  final String? locationId;
  final Money? salePrice;

  /// Ниже этой цены отпускает только владелец.
  final Money? minPrice;

  String get title => model ?? text;

  /// Покупатель торгуется с нами прямо сейчас.
  bool get countered => myStatus == 'countered' && buyerPrice != null;

  /// Ход за нами. Чужой запрос на товар, которого у нас нет, не тревожит.
  bool get needsAnswer =>
      open &&
      (countered ||
          awaitingApproval ||
          myPrice == null && (variantId != null || kind == TorgKind.tradeIn));

  /// Наша цена сейчас лучшая.
  bool get leading =>
      myPrice != null && bestPrice != null && myPrice == bestPrice;

  /// Агент нашёл цену, но она выше порога: ждёт «Отдать за».
  bool get awaitingApproval => myStatus == 'suggested';

  /// Покупатель выбрал наше предложение.
  bool get won => myStatus == 'accepted';

  /// Запрос ещё принимает цены.
  bool get open => status == 'open';

  /// Сколько осталось до конца живого раунда; ноль — раунд прошёл, но
  /// запрос открыт до вечера и цену ещё можно дать.
  Duration leftIn(DateTime now) {
    final left = createdAt.add(roundLength).difference(now);
    return left.isNegative ? Duration.zero : left;
  }
}

/// Что агент ответил бы на модель прямо сейчас: пробный торг.
@immutable
final class AgentTrial {
  const new({
    required this.product,
    required this.price,
    required this.salePrice,
    required this.needsApproval,
    this.perk,
  });

  factory fromRow(Map<String, Object?> row) => AgentTrial(
    product: row['product'] as String? ?? '',
    price: moneyFrom(row['price_minor'], 'KGS'),
    salePrice: moneyFrom(row['sale_price_minor'], 'KGS'),
    needsApproval: row['needs_approval'] == true,
    perk: row['perk'] as String?,
  );

  final String product;
  final Money price;
  final Money salePrice;
  final bool needsApproval;
  final String? perk;
}

/// Витрина и правила агента магазина (F-10).
@immutable
final class MarketSettings {
  const new({
    this.showcaseEnabled = false,
    this.agentEnabled = false,
    this.maxDiscountPct = 3,
    this.gift,
    this.ordersToday = 0,
    this.soldWeek = 0,
    this.minMarginPct = 5,
    this.maxDiscount = const Money(200000, Currency.kgs),
    this.askFrom,
    this.showcaseItems = 0,
  });

  factory fromRow(Map<String, Object?> row) => MarketSettings(
    showcaseEnabled: row['showcase_enabled'] == true,
    agentEnabled: row['agent_enabled'] == true,
    maxDiscountPct: (row['max_discount_pct'] as num?)?.toInt() ?? 3,
    gift: row['gift'] as String?,
    ordersToday: (row['orders_today'] as num?)?.toInt() ?? 0,
    soldWeek: (row['sold_week'] as num?)?.toInt() ?? 0,
    minMarginPct: (row['min_margin_pct'] as num?)?.toInt() ?? 5,
    maxDiscount: moneyFrom(row['max_discount_minor'] ?? 200000, 'KGS'),
    askFrom: row['ask_from_minor'] == null
        ? null
        : moneyFrom(row['ask_from_minor'], 'KGS'),
    showcaseItems: (row['showcase_items'] as num?)?.toInt() ?? 0,
  );

  final bool showcaseEnabled;
  final bool agentEnabled;

  /// Старое правило в процентах; агент теперь считает скидку в сомах.
  final int maxDiscountPct;

  /// Подарки к цене: «чехол, стекло».
  final String? gift;
  final int ordersToday;
  final int soldWeek;

  /// Агент не опускается ниже закупки плюс этот процент.
  final int minMarginPct;

  /// Скидка от ценника не больше этой суммы.
  final Money maxDiscount;

  /// С этой цены агент спрашивает владельца. `null` — никогда.
  final Money? askFrom;

  /// Сколько товаров сейчас на витрине.
  final int showcaseItems;

  MarketSettings copyWith({
    bool? showcaseEnabled,
    bool? agentEnabled,
    String? gift,
    int? minMarginPct,
    Money? maxDiscount,
    Money? Function()? askFrom,
  }) => MarketSettings(
    showcaseEnabled: showcaseEnabled ?? this.showcaseEnabled,
    agentEnabled: agentEnabled ?? this.agentEnabled,
    maxDiscountPct: maxDiscountPct,
    gift: gift ?? this.gift,
    ordersToday: ordersToday,
    soldWeek: soldWeek,
    minMarginPct: minMarginPct ?? this.minMarginPct,
    maxDiscount: maxDiscount ?? this.maxDiscount,
    askFrom: askFrom == null ? this.askFrom : askFrom(),
    showcaseItems: showcaseItems,
  );
}

/// Как связаться с магазином.
@immutable
final class ShopContact {
  const new({this.phone, this.replyMinutes, this.name, this.online = false});

  /// Номер для WhatsApp и звонка. `null` — владелец его не указал.
  final String? phone;

  /// Обычная скорость ответа. `null` — переписок пока мало.
  final int? replyMinutes;

  /// Кто отвечает покупателям. `null` — владелец имя не указал.
  final String? name;

  /// Кто-то из магазина сейчас в приложении.
  final bool online;
}

/// Часы работы магазина по местному времени, «10:00» – «20:00».
@immutable
final class ShopHours {
  const new({required this.opens, required this.closes});

  final String opens;
  final String closes;

  /// Закрытие раньше открытия — магазин работает за полночь.
  bool isOpen(DateTime now) {
    final at = now.hour * 60 + now.minute;
    final from = _minutes(opens);
    final to = _minutes(closes);
    return from <= to ? at >= from && at < to : at >= from || at < to;
  }

  static int _minutes(String time) {
    final [hour, minute] = time.split(':').map(int.parse).toList();
    return hour * 60 + minute;
  }
}

/// Цена товара с какого-то момента.
@immutable
final class PricePoint {
  const new({required this.variantId, required this.price, required this.at});

  final String variantId;
  final Money price;
  final DateTime at;
}

/// Лучшая цена среди магазинов по дням, от старых к новым. Магазины меняют
/// цены в разное время, поэтому на каждый момент берём последнюю известную
/// цену каждого и из них меньшую. Другие валюты, чем у [currency], не
/// сравниваем.
List<PricePoint> bestPriceHistory(
  List<PricePoint> points, {
  required Currency currency,
}) {
  final sorted = points.where((p) => p.price.currency == currency).toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  final current = <String, Money>{};
  final result = <PricePoint>[];
  for (final point in sorted) {
    current[point.variantId] = point.price;
    final best = current.values.reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
    final last = result.lastOrNull;
    if (last == null || last.price != best) {
      result.add(
        PricePoint(variantId: point.variantId, price: best, at: point.at),
      );
    }
  }
  return result;
}

/// Событие ленты Маркета.
@immutable
final class MarketEvent {
  const new({
    required this.isDrop,
    required this.variantId,
    required this.shopName,
    required this.title,
    required this.price,
    this.oldPrice,
    this.qty = 0,
  });

  factory fromRow(Map<String, Object?> row) {
    final variant = row['variant_name'] as String? ?? '';
    final product = row['product_name'] as String? ?? '';
    return MarketEvent(
      isDrop: row['kind'] == 'drop',
      variantId: row['variant_id'] as String? ?? '',
      shopName: row['shop_name'] as String? ?? '',
      title: variant.isEmpty ? product : '$product $variant',
      price: moneyFrom(row['price_minor'], row['currency']),
      oldPrice: row['old_price_minor'] == null
          ? null
          : moneyFrom(row['old_price_minor'], row['currency']),
      qty: (row['qty'] as num?)?.toInt() ?? 0,
    );
  }

  /// Цена упала; иначе — товар привезли.
  final bool isDrop;
  final String variantId;
  final String shopName;
  final String title;
  final Money price;
  final Money? oldPrice;
  final int qty;
}

/// Событие в истории телефона.
@immutable
final class PassportEvent {
  const new({required this.kind, required this.shop, this.at});

  final String kind;
  final String shop;
  final DateTime? at;
}

/// Паспорт вещи по IMEI.
@immutable
final class ItemPassport {
  const new({
    required this.found,
    this.imeiMasked,
    this.productName,
    this.variantName,
    this.condition,
    this.batteryPct,
    this.hasOpenDebt = false,
    this.warrantyUntil,
    this.history = const [],
  });

  factory fromJson(Map<String, Object?> json) => ItemPassport(
    found: json['found'] == true,
    imeiMasked: json['imei_masked'] as String?,
    productName: json['product_name'] as String?,
    variantName: json['variant_name'] as String?,
    condition: json['condition'] as String?,
    batteryPct: (json['battery_pct'] as num?)?.toInt(),
    hasOpenDebt: json['has_open_debt'] == true,
    warrantyUntil: dateFrom(json['warranty_until']),
    history: [
      for (final e in (json['history'] as List<Object?>? ?? const []))
        if (e is Map)
          PassportEvent(
            kind: e['kind'] as String? ?? '',
            shop: e['shop'] as String? ?? '',
            at: dateFrom(e['at']),
          ),
    ],
  );

  final bool found;
  final String? imeiMasked;
  final String? productName;
  final String? variantName;
  final String? condition;
  final int? batteryPct;
  final bool hasOpenDebt;
  final DateTime? warrantyUntil;
  final List<PassportEvent> history;
}

/// Ошибки маркета.
sealed class MarketFailure extends Failure implements Exception {
  const new();
}

final class MarketNetworkError extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи';
}

final class MarketNotAvailable extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Товар уже не в наличии';
}

final class MarketRequestClosed extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Торг закрыт';
}

final class MarketBelowMinPrice extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Ниже минимальной цены';
}

/// Покупатель исчерпал просьбы о скидке в этом магазине.
final class MarketTooManyAsks extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'слишком много просьб о скидке';
}

final class MarketInvalidImei extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Неверный IMEI';
}

final class MarketNotAllowed extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Нет прав';
}

final class MarketUnexpected extends MarketFailure {
  const new(this.message);

  final String message;

  @override
  String get debugMessage => message;
}
