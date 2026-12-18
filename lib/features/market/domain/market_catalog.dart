part of 'market.dart';

// Витрина: предложения магазинов, карточка товара, история цен, события.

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
