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
  group('Агент Торга (F-10)', () {
    final calls = <(String, Map<String, Object?>)>[];
    Object? reply;
    late MarketRepository repository;

    setUp(() {
      calls.clear();
      repository = MarketRepository(
        rpc: (function, params) async {
          calls.add((function, params));
          return reply;
        },
        newId: () => 'id-1',
      );
    });

    test('цена агента выше порога ждёт «Отдать за», таймер раунда', () {
      final created = DateTime.utc(2026, 12, 11, 10);
      final request = ShopRequest.fromRow({
        'id': 'r1',
        'text': 'iPhone 15 Pro',
        'kind': 'buy',
        'query': const {'model': 'iPhone 15 Pro 256'},
        'created_at': created.toIso8601String(),
        'status': 'open',
        'target_price_minor': 9500000,
        'my_price_minor': 9340000,
        'my_status': 'suggested',
        'my_by_agent': true,
        'my_perk': 'чехол',
        'my_product': 'iPhone 15 Pro 256 ГБ',
      });
      expect(request.awaitingApproval, isTrue);
      expect(request.won, isFalse);
      expect(request.myByAgent, isTrue);
      expect(request.model, 'iPhone 15 Pro 256');
      expect(
        request.leftIn(created.add(const Duration(seconds: 22))),
        const Duration(seconds: 38),
      );
      expect(
        request.leftIn(created.add(const Duration(hours: 1))),
        Duration.zero,
      );
    });

    test('правила агента читаются и уходят на сервер', () async {
      final settings = MarketSettings.fromRow(const {
        'showcase_enabled': true,
        'agent_enabled': true,
        'gift': 'чехол, стекло',
        'min_margin_pct': 5,
        'max_discount_minor': 200000,
        'ask_from_minor': 9000000,
        'showcase_items': 214,
      });
      expect(settings.askFrom, Money.major(90000, Currency.kgs));
      expect(settings.showcaseItems, 214);
      final never = settings.copyWith(askFrom: () => null);
      expect(never.askFrom, isNull);
      expect(never.gift, 'чехол, стекло');

      reply = null;
      await repository.saveSettings('org', never.copyWith(minMarginPct: 7));
      final p = calls.single.$2['p']! as Map;
      expect(p['min_margin_pct'], 7);
      expect(p['max_discount_minor'], 200000);
      expect(p['ask_from_minor'], isNull);
    });

    test('«Отдать за» и пробный торг', () async {
      reply = null;
      expect(
        (await repository.approveOffer(requestId: 'r1', orgId: 'org')).isOk,
        isTrue,
      );
      expect(calls.single.$1, 'torg_approve_offer');

      reply = [
        {
          'product': 'iPhone 15 128 ГБ',
          'price_minor': 6620000,
          'sale_price_minor': 6799000,
          'perk': 'чехол',
          'needs_approval': false,
        },
      ];
      final trial = (await repository.tryAgent('org', 'iPhone 15')).valueOrNull;
      expect(trial!.price, Money.major(66200, Currency.kgs));
      expect(trial.needsApproval, isFalse);

      reply = <Object?>[];
      expect((await repository.tryAgent('org', 'Nokia')).valueOrNull, isNull);
    });
  });
}
