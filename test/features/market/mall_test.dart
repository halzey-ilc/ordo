import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/market/domain/mall.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/variant_parts.dart';

MarketOffer _offer(String shop, String address, {String variant = '128 ГБ'}) =>
    MarketOffer(
      variantId: '$shop-$variant',
      orgId: shop,
      shopName: shop,
      locationId: 'l-$shop',
      locationName: address,
      locationAddress: address,
      productName: 'iPhone 15',
      variantName: variant,
      isSerial: true,
      price: Money.major(74900, Currency.kgs),
      qty: 1,
    );

PricePoint _p(String variant, int som, int day, [Currency? c]) => PricePoint(
  variantId: variant,
  price: Money.major(som, c ?? Currency.kgs),
  at: DateTime(2026, 12, day),
);

void main() {
  test('адрес: здание, этаж и номер', () {
    final a = MallAddress.parse('ЦУМ, 2 этаж, место 45');
    expect((a.building, a.floor, a.unit), ('ЦУМ', 2, 45));
    final b = MallAddress.parse('Old Bishkek, павильон 12');
    expect((b.building, b.floor, b.unit), ('Old Bishkek', null, 12));
    final c = MallAddress.parse('ЦУМ, 3-й этаж, бутик №310');
    expect((c.floor, c.unit), (3, 310));
    expect(MallAddress.parse('Базар').floor, isNull);
  });

  test('здания: по числу магазинов, внутри по номерам', () {
    final malls = Mall.from([
      _offer('Далёкий', 'Old Bishkek, павильон 12'),
      _offer('Б', 'ЦУМ, 3 этаж, бутик 310'),
      _offer('А', 'ЦУМ, 2 этаж, бутик 214'),
    ]);
    expect(malls.map((m) => m.name), ['ЦУМ', 'Old Bishkek']);
    expect(malls.first.shops.map((s) => s.name), ['А', 'Б']);
    expect(malls.first.floors, 3);
    expect(malls.first.onFloor(2).single.matches('214'), isTrue);
  });

  test('лучшая цена по времени: меньшая из последних цен магазинов', () {
    final history = bestPriceHistory([
      _p('b', 76000, 3),
      _p('a', 78000, 1),
      _p('a', 75000, 5),
      _p('b', 77000, 6),
      _p('c', 900, 4, Currency.usd),
    ], currency: Currency.kgs);
    expect(history.map((p) => p.price.amountMinor ~/ 100), [
      78000,
      76000,
      75000,
    ]);
  });

  test('память меняется, цвет остаётся', () {
    final variants = MarketProduct.group([
      _offer('а', 'ЦУМ', variant: '128 ГБ, чёрный'),
      _offer('б', 'ЦУМ', variant: '256 ГБ, белый'),
      _offer('в', 'ЦУМ', variant: '256 ГБ, чёрный'),
    ]);
    final black = variants.firstWhere(
      (v) => v.best.variantName == '128 ГБ, чёрный',
    );
    expect(
      withStorage(variants, black, '256 ГБ')?.best.variantName,
      '256 ГБ, чёрный',
    );
    expect(storageOf('Чехол'), isNull);
  });
}
