import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/torg_haggle.dart';
import 'package:ordo/features/market/presentation/torg_desk.dart';

Money som(int v) => Money.major(v, Currency.kgs);

ShopRequest request({
  String id = 'r1',
  int? mine = 93400,
  int? ask,
  int? target,
  String? status,
  String kind = 'buy',
  bool stock = true,
}) => ShopRequest.fromRow({
  'id': id,
  'text': 'iPhone',
  'kind': kind,
  'status': status == 'accepted' ? 'accepted' : 'open',
  'created_at': '2026-12-12T10:00:00Z',
  'target_price_minor': target == null ? null : target * 100,
  'my_price_minor': mine == null ? null : mine * 100,
  'my_status': status ?? (ask == null ? 'offered' : 'countered'),
  'buyer_price_minor': ask == null ? null : ask * 100,
  if (stock) ...{
    'variant_id': 'v1',
    'sale_price_minor': 9490000,
    'min_price_minor': 9000000,
  },
});

void main() {
  group('TorgHaggle', () {
    test('между своей ценой и просьбой — середина и сама просьба', () {
      final h = TorgHaggle(request(ask: 91000), manager: false);
      expect(h.quick, [som(92200), som(91000)]);
    });

    test('продавец не видит цену ниже минимальной, владелец видит', () {
      final r = request(ask: 88000);
      expect(TorgHaggle(r, manager: false).quick, [som(90700)]);
      expect(TorgHaggle(r, manager: true).quick, contains(som(88000)));
      expect(TorgHaggle(r, manager: false).allowed(som(89999)), isFalse);
    });

    test('шаг останавливается ровно на минимуме', () {
      final h = TorgHaggle(request(), manager: false);
      expect(h.softer(som(90300)), som(90000));
      expect(h.softer(som(90000)), isNull);
    });

    test('в trade-in магазин уступает вверх', () {
      final h = TorgHaggle(
        request(kind: 'trade_in', mine: 30000, ask: 34000, stock: false),
        manager: false,
      );
      expect(h.quick, [som(32000), som(34000)]);
      expect(h.softer(som(30000)), som(30500));
    });
  });

  test('покупателю предлагаем ровные цены ниже и его бюджет', () {
    final asks = quickAsks(som(93400), kind: TorgKind.buy, budget: som(90000));
    expect(asks, [som(91500), som(90000), som(89600)]);
    expect(quickAsks(som(30000), kind: TorgKind.tradeIn), [
      som(30600),
      som(31200),
    ]);
  });

  group('TorgDeskState', () {
    final now = DateTime(2026, 12, 12, 12);
    TorgDeskState take(
      TorgDeskState s,
      List<ShopRequest> r, {
      bool manager = true,
      DateTime? at,
    }) => s.take(r, manager: manager, now: at ?? now);

    test('просьба показывается один раз, новая цена — снова', () {
      final first = take(const TorgDeskState(), [request(ask: 92000)]);
      expect(first.notice?.buyerPrice, som(92000));
      final answered = take(first, [request(mine: 92500)]);
      expect(answered.notice, isNull);
      expect(answered.waiting, isEmpty);
      final again = take(answered, [request(mine: 92500, ask: 92000)]);
      expect(again.notice, isNull, reason: 'о 92 000 уже говорили');
      expect(again.waiting, hasLength(1));
      expect(take(again, [request(ask: 91000)]).notice, isNotNull);
    });

    test('агент сам ответил — продавца не дёргаем', () {
      expect(take(const TorgDeskState(), [request()]).notice, isNull);
    });

    test('цену выше порога решает только владелец', () {
      final r = [request(status: 'suggested')];
      expect(take(const TorgDeskState(), r, manager: false).notice, isNull);
      expect(take(const TorgDeskState(), r).notice, isNotNull);
    });

    test('чужой товар не тревожит', () {
      final r = request(mine: null, status: '', stock: false);
      expect(take(const TorgDeskState(), [r]).waiting, isEmpty);
    });

    test('«Позже» напоминает через положенное время', () {
      final r = request(ask: 92000);
      final key = TorgDeskState.keyOf(r);
      final s = TorgDeskState(
        loaded: true,
        seen: {key},
        later: {key: now.add(TorgDesk.remindAfter)},
      );
      expect(take(s, [r]).notice, isNull);
      expect(take(s, [r], at: now.add(TorgDesk.remindAfter)).notice, r);
    });

    test('поздравляем только со сделкой, которая случилась при нас', () {
      final won = request(status: 'accepted');
      final start = take(const TorgDeskState(), [won]);
      expect(start.deal, isNull);
      final live = take(start, [won, request(id: 'r2', ask: 92000)]);
      expect(live.deal, isNull);
      final deal = take(live, [won, request(id: 'r2', status: 'accepted')]);
      expect(deal.deal?.id, 'r2');
      expect(deal.notice, isNull);
    });
  });
}
