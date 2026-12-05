import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';

void main() {
  ShopDraft? draft({
    String shop = 'Мобильный мир',
    String location = 'ЦУМ',
    Niche niche = Niche.electronics,
    String? address,
  }) => ShopDraft.create(
    shopName: shop,
    niche: niche,
    locationName: location,
    locationAddress: address,
  ).valueOrNull;

  test('поля обрезаются, пустой адрес — null', () {
    final value = draft(shop: ' Мир ', location: ' ЦУМ ', address: '  ')!;
    expect(value.shopName, 'Мир');
    expect(value.locationName, 'ЦУМ');
    expect(value.locationAddress, isNull);
  });

  test('без названия магазина или точки нельзя', () {
    expect(
      ShopDraft.create(
        shopName: ' ',
        niche: Niche.electronics,
        locationName: 'ЦУМ',
      ).failureOrNull,
      isA<ShopNameEmpty>(),
    );
    expect(
      ShopDraft.create(
        shopName: 'Мир',
        niche: Niche.electronics,
        locationName: '',
      ).failureOrNull,
      isA<LocationNameEmpty>(),
    );
  });

  test('в Релизе 1 доступна только техника', () {
    expect(Niche.values.where((n) => n.isAvailable), [Niche.electronics]);
    expect(draft(niche: Niche.clothing), isNull);
  });

  test('слишком длинное название', () {
    expect(draft(shop: 'я' * 201), isNull);
    expect(draft(shop: 'я' * 200), isNotNull);
  });
}
