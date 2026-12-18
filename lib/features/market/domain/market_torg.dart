part of 'market.dart';

// Торг: запросы покупателя, предложения магазинов, проба агента.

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
