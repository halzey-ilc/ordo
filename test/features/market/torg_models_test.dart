import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/variant_parts.dart';

Money _som(int major) => Money.major(major, Currency.kgs);

MarketProduct _product(String variant, int price) => MarketProduct(
  offers: [
    MarketOffer(
      variantId: variant,
      orgId: 'o1',
      shopName: 'Tech Ala',
      locationId: 'l1',
      locationName: 'ЦУМ',
      productName: 'iPhone 15',
      variantName: variant,
      isSerial: true,
      price: _som(price),
      qty: 1,
    ),
  ],
);

void main() {
  group('предложение магазина', () {
    test('из ответа сервера: цены, агент, товар', () {
      final offer = TorgOffer.fromRow(const {
        'id': 'f1',
        'org_id': 'o1',
        'shop_name': 'Gadget City',
        'price_minor': 5990000,
        'currency': 'KGS',
        'list_price_minor': 6290000,
        'by_agent': true,
        'product_name': 'iPhone 15',
        'variant_name': '128 ГБ',
      });
      expect(offer.price, _som(59900));
      expect(offer.saved, _som(3000));
      expect(offer.byAgent, isTrue);
      expect(offer.item, 'iPhone 15 · 128 ГБ');
      expect(offer.status, 'offered');
      expect(offer.waiting, isFalse);
    });

    test('скидки нет, если цена не ниже ценника', () {
      final offer = TorgOffer.fromRow(const {
        'id': 'f1',
        'org_id': 'o1',
        'price_minor': 100,
        'list_price_minor': 100,
      });
      expect(offer.saved, isNull);
      expect(offer.item, isNull);
    });

    test('покупатель попросил свою цену — ждём магазин', () {
      final offer = TorgOffer.fromRow(const {
        'id': 'f1',
        'org_id': 'o1',
        'price_minor': 100,
        'status': 'countered',
        'buyer_price_minor': 90,
      });
      expect(offer.waiting, isTrue);
    });
  });

  group('запрос глазами магазина', () {
    final created = DateTime(2026, 12, 18, 10);
    ShopRequest request({
      String status = 'open',
      String? myStatus,
      Money? myPrice,
      Money? best,
      Money? buyer,
      String? variant,
      TorgKind kind = TorgKind.buy,
    }) => ShopRequest(
      id: 'r1',
      text: 'iPhone 15 до 60 тысяч',
      kind: kind,
      createdAt: created,
      status: status,
      myStatus: myStatus,
      myPrice: myPrice,
      bestPrice: best,
      buyerPrice: buyer,
      variantId: variant,
    );

    test('ход за нами: товар есть, цены ещё не дали', () {
      expect(request(variant: 'v1').needsAnswer, isTrue);
      expect(
        request().needsAnswer,
        isFalse,
        reason: 'товара нет — не тревожим',
      );
      expect(request(kind: TorgKind.tradeIn).needsAnswer, isTrue);
    });

    test('покупатель торгуется или агент ждёт «Отдать за»', () {
      final countered = request(
        myStatus: 'countered',
        myPrice: _som(61000),
        buyer: _som(59000),
      );
      expect(countered.countered, isTrue);
      expect(countered.needsAnswer, isTrue);
      final suggested = request(myStatus: 'suggested', myPrice: _som(61000));
      expect(suggested.awaitingApproval, isTrue);
      expect(suggested.needsAnswer, isTrue);
    });

    test('закрытый запрос ответа не ждёт', () {
      expect(request(status: 'closed', variant: 'v1').needsAnswer, isFalse);
    });

    test('лидируем, когда наша цена лучшая', () {
      expect(request(myPrice: _som(60000), best: _som(60000)).leading, isTrue);
      expect(request(myPrice: _som(61000), best: _som(60000)).leading, isFalse);
    });

    test('живой раунд: 60 секунд, потом ноль, а не минус', () {
      final r = request();
      expect(
        r.leftIn(created.add(const Duration(seconds: 20))),
        const Duration(seconds: 40),
      );
      expect(r.leftIn(created.add(const Duration(minutes: 5))), Duration.zero);
    });

    test('модель из разобранного запроса', () {
      final r = ShopRequest.fromRow(const {
        'id': 'r1',
        'text': 'хочу айфон',
        'query': {'model': 'iPhone 15'},
        'my_product': '',
        'min_price_minor': 5500000,
      });
      expect(r.title, 'iPhone 15');
      expect(r.myProduct, isNull);
      expect(r.minPrice, _som(55000));
    });
  });

  group('память и цвет варианта', () {
    test('память из названия', () {
      expect(storageOf('128 ГБ, чёрный'), '128 ГБ');
      expect(storageOf('1 TB Natural'), '1 TB');
      expect(storageOf('чёрный'), isNull);
    });

    test('другая память того же цвета, иначе самый первый с этой памятью', () {
      final variants = [
        _product('128 ГБ, чёрный', 60000),
        _product('256 ГБ, синий', 70000),
        _product('256 ГБ, чёрный', 72000),
      ];
      expect(
        withStorage(variants, variants[0], '256 ГБ')!.best.variantName,
        '256 ГБ, чёрный',
      );
      expect(
        withStorage(
          variants,
          _product('128 ГБ, белый', 1),
          '256 ГБ',
        )!.best.variantName,
        '256 ГБ, синий',
      );
      expect(withStorage(variants, variants[0], '512 ГБ'), isNull);
    });
  });
}
