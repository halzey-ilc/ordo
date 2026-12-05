import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/catalog/domain/product.dart';

void main() {
  const price = Money(90000, Currency.kgs);

  NewProduct? create(String name, [Money money = price]) => NewProduct.create(
    name: name,
    tracking: ProductTracking.quantity,
    price: money,
  ).valueOrNull;

  test('название обрезается по краям', () {
    expect(create('  Чехол  ')?.name, 'Чехол');
  });

  test('пустое и слишком длинное название не создают товар', () {
    expect(
      NewProduct.create(
        name: '   ',
        tracking: ProductTracking.quantity,
        price: price,
      ).failureOrNull,
      isA<ProductNameEmpty>(),
    );
    expect(
      NewProduct.create(
        name: 'я' * (NewProduct.maxNameLength + 1),
        tracking: ProductTracking.quantity,
        price: price,
      ).failureOrNull,
      isA<ProductNameTooLong>(),
    );
    expect(create('я' * NewProduct.maxNameLength), isNotNull);
  });

  test('отрицательная цена запрещена, нулевая допустима', () {
    expect(create('Подарок', const Money(0, Currency.kgs)), isNotNull);
    expect(create('Чехол', const Money(-1, Currency.kgs)), isNull);
  });

  test('код способа учёта совпадает с базой', () {
    expect(ProductTracking.fromCode('serial'), ProductTracking.serial);
    expect(ProductTracking.fromCode('quantity'), ProductTracking.quantity);
    expect(() => ProductTracking.fromCode('box'), throwsArgumentError);
  });
}
