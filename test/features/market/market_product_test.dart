import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/market/domain/market.dart';

MarketOffer _offer(
  String org,
  int som, {
  int qty = 1,
  String name = 'iPhone 15',
  int? warranty,
}) => MarketOffer(
  variantId: '$org-$name',
  orgId: org,
  shopName: org,
  locationId: 'l-$org',
  locationName: 'ЦУМ',
  productName: name,
  variantName: '128 ГБ',
  isSerial: true,
  price: Money.major(som, Currency.kgs),
  qty: qty,
  warrantyMonths: warranty,
);

void main() {
  test('диапазон цен и самая длинная гарантия', () {
    final product = MarketProduct.group([
      _offer('b', 79500, warranty: 6),
      _offer('a', 74900, warranty: 12),
      _offer('c', 76200),
    ]).single;
    expect(product.best.price, Money.major(74900, Currency.kgs));
    expect(product.maxPrice, Money.major(79500, Currency.kgs));
    expect(product.warrantyMonths, 12);
  });

  test('сортировка «больше в наличии» не трогает исходный порядок', () {
    final product = MarketProduct.group([
      _offer('a', 74900),
      _offer('b', 75500, qty: 6),
      _offer('c', 76200, qty: 6),
    ]).single;
    expect(product.sorted(MarketSort.inStock).map((o) => o.orgId), [
      'b',
      'c',
      'a',
    ]);
    expect(product.sorted(MarketSort.cheaper).map((o) => o.orgId), [
      'a',
      'b',
      'c',
    ]);
  });

  test('популярное: больше магазинов выше, затем больше штук', () {
    final products = MarketProduct.group([
      _offer('a', 17800, name: 'AirPods'),
      _offer('a', 74900),
      _offer('b', 75500),
      _offer('a', 68900, name: 'Galaxy', qty: 5),
    ]);
    expect(MarketProduct.popular(products).map((p) => p.best.productName), [
      'iPhone 15',
      'Galaxy',
      'AirPods',
    ]);
  });
}
