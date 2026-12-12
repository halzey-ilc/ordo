import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';

CatalogProduct _product(int onHand) => CatalogProduct(
  id: 'p',
  name: 'Чехол',
  tracking: ProductTracking.quantity,
  variantCount: 1,
  onHand: onHand,
);

void main() {
  // Одна штука в день.
  const pace = StockPace(sold: {'p': 30});

  test('запаса на неделю и меньше — пора заказать на две недели', () {
    expect(pace.advice(_product(5)), (left: 5, days: 5, order: 9));
    expect(pace.advice(_product(0)), (left: 0, days: 0, order: 14));
  });

  test('запаса хватает — заказывать рано', () {
    expect(pace.advice(_product(20)), (left: 20, days: 20, order: 0));
  });

  test('продаж мало — совета нет', () {
    expect(const StockPace(sold: {'p': 2}).advice(_product(5)), isNull);
  });
}
