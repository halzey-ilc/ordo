import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/catalog/domain/product.dart';

/// Остаток товара на одной точке.
typedef PlaceStock = ({String locationId, String name, int qty});

/// Запас товара: сколько осталось, на сколько дней и сколько заказать.
/// `order` = 0 — заказывать рано.
typedef StockAdvice = ({int left, int days, int order});

/// Темп продаж и раскладка остатков по точкам. Отдельно от списка товаров:
/// список нужен кассе и поиску сразу, а эта сводка — только складу.
@immutable
final class StockPace {
  const new({
    this.sold = const {},
    this.places = const {},
    this.variants = const {},
    this.value = const Money.zero(Currency.kgs),
  });

  /// За сколько дней считаем продажи.
  static const windowDays = 30;

  /// Тревога о запасе появляется, когда его осталось на неделю.
  static const alertDays = 7;

  /// Заказываем запас на две недели вперёд.
  static const orderDays = 14;

  /// Меньше трёх продаж за месяц — темпа ещё нет, прогноз был бы гаданием.
  static const minSold = 3;

  /// Продано штук за [windowDays] по товарам.
  final Map<String, int> sold;

  /// Остатки по точкам, только где товар есть.
  final Map<String, List<PlaceStock>> places;

  /// Варианты, которые есть в наличии: цвет и память.
  final Map<String, List<String>> variants;

  /// Сколько уходит в день. 0 — реже одной штуки.
  int perDay(String productId) => (sold[productId] ?? 0) ~/ windowDays;

  /// Стоимость всего склада в розничных ценах, только товары в сомах.
  final Money value;

  /// На сколько полных дней хватит остатка. `null` — темпа нет.
  int? daysLeft(CatalogProduct product) {
    final qty = sold[product.id] ?? 0;
    if (qty < minSold || product.isOut) return null;
    return product.onHand * windowDays ~/ qty;
  }

  /// Сколько заказать, чтобы хватило на [orderDays].
  int toOrder(CatalogProduct product) {
    final need = ((sold[product.id] ?? 0) * orderDays / windowDays).ceil();
    return math.max(1, need - product.onHand);
  }

  /// Совет по запасу: кончился или кончится за [alertDays] — пора
  /// заказать. `null` — продаж мало, советовать не на чем.
  StockAdvice? advice(CatalogProduct product) {
    if ((sold[product.id] ?? 0) < minSold) return null;
    final days = daysLeft(product) ?? 0;
    return (
      left: math.max(0, product.onHand),
      days: days,
      order: days <= alertDays ? toOrder(product) : 0,
    );
  }

  /// Товары, которые кончатся за [alertDays]: самые срочные первыми.
  List<CatalogProduct> runningOut(List<CatalogProduct> products) {
    final urgent = [
      for (final p in products)
        if (daysLeft(p) case final days? when days <= alertDays) (p, days),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final (p, _) in urgent) p];
  }

  /// Точки в постоянном порядке: цвет точки не меняется от товара к товару.
  List<({String id, String name})> get locations {
    final names = <String, String>{
      for (final list in places.values)
        for (final p in list) p.locationId: p.name,
    };
    return [for (final e in names.entries) (id: e.key, name: e.value)]
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
