import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/market/data/market_repository.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, Object?> _row(
  String org,
  String variant,
  int price, {
  int qty = 3,
}) => {
  'variant_id': variant,
  'org_id': org,
  'shop_name': 'Shop $org',
  'location_id': 'l-$org',
  'location_name': 'ЦУМ',
  'product_name': 'iPhone 15',
  'variant_name': '128 ГБ',
  'is_serial': true,
  'price_minor': price,
  'currency': 'KGS',
  'qty': qty,
};

void main() {
  group('TorgDraft.parse', () {
    test('модель, бюджет, срок и trade-in из одной фразы', () {
      final draft = TorgDraft.parse(
        'iPhone 15, до 62 тысяч, нужен сегодня. Свой 12-й отдам в зачёт',
      );
      expect(draft.model, 'iPhone 15');
      expect(draft.budget, Money.major(62000, Currency.kgs));
      expect(draft.when, 'сегодня');
      expect(draft.tradeIn, 'Свой 12-й отдам в зачёт');
    });

    test('бюджет полным числом и «к»', () {
      expect(
        TorgDraft.parse('Galaxy A55 до 30000').budget,
        Money.major(30000, Currency.kgs),
      );
      expect(
        TorgDraft.parse('AirPods, до 15к').budget,
        Money.major(15000, Currency.kgs),
      );
    });

    test('пустая фраза', () {
      expect(TorgDraft.parse('  ').isEmpty, isTrue);
    });
  });

  test('один товар в разных магазинах — одна карточка, дешёвый первым', () {
    final products = MarketProduct.group([
      MarketOffer.fromRow(_row('a', 'v1', 6799000)),
      MarketOffer.fromRow(_row('b', 'v9', 6499000, qty: 1)),
    ]);
    expect(products, hasLength(1));
    expect(products.single.shops, 2);
    expect(products.single.qty, 4);
    expect(products.single.best.orgId, 'b');
  });

  group('MarketRepository', () {
    final calls = <(String, Map<String, Object?>)>[];
    Object? reply;
    Exception? error;
    late MarketRepository repository;

    setUp(() {
      calls.clear();
      error = null;
      repository = MarketRepository(
        rpc: (function, params) async {
          calls.add((function, params));
          if (error case final e?) throw e;
          return reply;
        },
        newId: () => 'id-1',
      );
    });

    test('бронь по цене из торга', () async {
      reply = [
        {'id': 'id-1', 'code': '0427', 'status': 'new', 'total_minor': 6590000},
      ];
      final offer = MarketOffer.fromRow(_row('a', 'v1', 6799000));
      final order = (await repository.placeOrder(
        offer,
        torgOfferId: 'o1',
      )).valueOrNull!;
      expect(order.code, '0427');
      expect(order.total, Money.major(65900, Currency.kgs));
      final (function, params) = calls.single;
      expect(function, 'market_place_order');
      expect((params['p']! as Map)['offer_id'], 'o1');
    });

    test('ошибки сервера понятны человеку', () async {
      error = const PostgrestException(message: 'not_available');
      final offer = MarketOffer.fromRow(_row('a', 'v1', 6799000));
      expect(
        (await repository.placeOrder(offer)).failureOrNull,
        isA<MarketNotAvailable>(),
      );
      error = const PostgrestException(message: 'x', code: '42501');
      expect(
        (await repository.shopOrders('org')).failureOrNull,
        isA<MarketNotAllowed>(),
      );
    });

    test('запрос в торг уходит с разобранной фразой', () async {
      reply = 'id-1';
      final draft = TorgDraft.parse('iPhone 15, до 62 тысяч');
      expect((await repository.createRequest(draft)).valueOrNull, 'id-1');
      final p = calls.single.$2['p']! as Map;
      expect(p['model'], 'iPhone 15');
      expect(p['budget_minor'], 6200000);
      expect(p['kind'], 'buy');
    });

    test('паспорт вещи', () async {
      reply = {
        'found': true,
        'product_name': 'iPhone 12',
        'has_open_debt': false,
        'history': [
          {'kind': 'sold', 'shop': 'iStore', 'at': '2024-05-01T10:00:00Z'},
        ],
      };
      final passport = (await repository.passport('x')).valueOrNull!;
      expect(passport.found, isTrue);
      expect(passport.history.single.kind, 'sold');
    });
  });
}
