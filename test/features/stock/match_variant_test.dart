import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/domain/match_variant.dart';
import 'package:ordo/features/stock/domain/stock.dart';

StockVariant _v(String product, String variant) => StockVariant(
  variantId: '$product $variant',
  productId: product,
  productName: product,
  variantName: variant,
  isSerial: true,
  salePrice: Money.major(1, Currency.kgs),
  minPrice: Money.major(1, Currency.kgs),
);

void main() {
  final catalog = [
    _v('iPhone 15', '128 ГБ · чёрный'),
    _v('iPhone 15', '128 ГБ · синий'),
    _v('iPhone 15', '256 ГБ · чёрный'),
    _v('iPhone 15 Pro', '128 ГБ · чёрный'),
    _v('Galaxy S24', '256 ГБ · серый'),
  ];
  String? match(String text) => matchVariant(text, catalog)?.variantId;

  test('наклейка Apple: модель, память и цвет', () {
    expect(match('iPhone 15, 128GB, Black\nModel A3090'), catalog[0].variantId);
    expect(match('iPhone 15, Blue, 128GB'), catalog[1].variantId);
  });

  test('Pro не путается с обычным', () {
    expect(match('iPhone 15 Pro 128GB Black'), catalog[3].variantId);
  });

  test('цвет не прочитался: выбирает человек', () {
    expect(match('iPhone 15 128GB'), isNull);
  });

  test('чужая модель не подставляется', () {
    expect(match('Redmi Note 13 256GB'), isNull);
  });
}
