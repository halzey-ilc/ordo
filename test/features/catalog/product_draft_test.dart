import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';

Money _som(int som) => Money.major(som, Currency.kgs);

VariantDraft _v(String name, [int som = 100]) =>
    VariantDraft.create(name: name, salePrice: _som(som)).valueOrNull!;

void main() {
  group('VariantDraft', () {
    test('минимальная цена по умолчанию равна розничной', () {
      final v = _v('128 ГБ', 67990);
      expect(v.minPrice, _som(67990));
    });

    test('минимальная выше розничной — ошибка', () {
      expect(
        VariantDraft.create(
          name: '',
          salePrice: _som(100),
          minPrice: _som(101),
        ).failureOrNull,
        isA<MinPriceAboveSale>(),
      );
    });

    test('гарантия до 120 месяцев', () {
      expect(
        VariantDraft.create(
          name: '',
          salePrice: _som(1),
          warrantyMonths: 121,
        ).failureOrNull,
        isA<WarrantyInvalid>(),
      );
    });

    test('пустые значения свойств не сохраняются', () {
      final v = VariantDraft.create(
        name: '',
        salePrice: _som(1),
        attributes: {'color': '', 'memory': 128, 'x': null},
        barcode: '  ',
      ).valueOrNull!;
      expect(v.attributes, {'memory': 128});
      expect(v.barcode, isNull);
    });
  });

  group('ProductDraft', () {
    test('пустое и слишком длинное название', () {
      expect(
        ProductDraft.create(
          name: '  ',
          tracking: .quantity,
          variants: [_v('')],
        ).failureOrNull,
        isA<ProductNameEmpty>(),
      );
      expect(
        ProductDraft.create(
          name: 'а' * 301,
          tracking: .quantity,
          variants: [_v('')],
        ).failureOrNull,
        isA<ProductNameTooLong>(),
      );
    });

    test('нужен хотя бы один вариант', () {
      expect(
        ProductDraft.create(
          name: 'Чехол',
          tracking: .quantity,
          variants: [],
        ).failureOrNull,
        isA<NoVariants>(),
      );
    });

    test('у нескольких вариантов названия обязательны и различны', () {
      expect(
        ProductDraft.create(
          name: 'iPhone',
          tracking: .serial,
          variants: [_v('128'), _v('')],
        ).failureOrNull,
        isA<VariantNameEmpty>(),
      );
      expect(
        ProductDraft.create(
          name: 'iPhone',
          tracking: .serial,
          variants: [_v('128 ГБ'), _v('128 гб')],
        ).failureOrNull,
        isA<VariantNameDuplicate>(),
      );
    });

    test('один вариант может быть без названия, бренд обрезается', () {
      final p = ProductDraft.create(
        name: ' Чехол ',
        brand: '  ',
        tracking: .quantity,
        variants: [_v('')],
      ).valueOrNull!;
      expect(p.name, 'Чехол');
      expect(p.brand, isNull);
    });
  });

  test('parseSom: целые сомы, пробелы допустимы', () {
    expect(parseSom('67 990'), _som(67990));
    expect(parseSom('12,5'), isNull);
    expect(parseSom(''), isNull);
    expect(parseSom('-1'), isNull);
  });
}
