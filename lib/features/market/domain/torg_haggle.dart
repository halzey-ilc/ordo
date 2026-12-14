import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/market/domain/market.dart';

/// Средняя цена до 100 сом: ровные числа проще назвать вслух.
Money _middle(Money a, Money b) =>
    Money((a.amountMinor + b.amountMinor) ~/ 20000 * 10000, a.currency);

/// Ход торга глазами магазина: с какой цены начать, куда можно уступить и
/// что предложить одной кнопкой.
///
/// При продаже магазин уступает вниз, при приёме в trade-in — вверх.
@immutable
final class TorgHaggle {
  const new(this.request, {required this.manager});

  final ShopRequest request;

  /// Владелец и администратор могут уступить ниже минимальной цены.
  final bool manager;

  static const step = Money(50000, Currency.kgs);

  bool get buying => request.kind == TorgKind.tradeIn;

  /// Чего хочет покупатель: просьба именно к нам или его бюджет.
  Money? get wish => request.buyerPrice ?? request.target;

  Money? get start =>
      request.myPrice ?? (buying ? request.target : request.salePrice);

  /// Ниже не пустит сервер; владельцу предела нет.
  Money? get floor => buying || manager ? null : request.minPrice;

  bool allowed(Money price) =>
      price.isPositive && (floor == null || price >= floor!);

  /// Шаг навстречу покупателю; `null` — дальше нельзя.
  Money? softer(Money price) {
    final next = buying ? price + step : price - step;
    final bottom = floor;
    if (bottom != null && next < bottom) return price > bottom ? bottom : null;
    return next.isPositive ? next : null;
  }

  Money? harder(Money price) {
    final next = buying ? price - step : price + step;
    return next.isPositive ? next : null;
  }

  /// До трёх цен на одно касание, от своей к просьбе покупателя.
  List<Money> get quick {
    final from = start;
    if (from == null) return [?wish].where(allowed).toList();
    final want = wish;
    final near = softer(from);
    final closer = want != null && (buying ? want > from : want < from);
    final prices = {
      if (closer) ...{
        _middle(from, want),
        want,
      } else ...{
        ?near,
        ?(near == null ? null : softer(near)),
      },
    }.where((p) => p != from && allowed(p)).toList();
    if (closer && prices.isEmpty && near != null) prices.add(near);
    return prices;
  }
}

/// Что покупателю попросить у магазина одной кнопкой: бюджет и ровные шаги.
List<Money> quickAsks(Money price, {required TorgKind kind, Money? budget}) {
  final sign = kind == TorgKind.tradeIn ? 1 : -1;
  Money by(int pct) {
    final raw = price.amountMinor * (100 + sign * pct) ~/ 100;
    return Money(raw ~/ 10000 * 10000, price.currency);
  }

  final useful = {
    by(2),
    by(4),
    if (budget != null && (sign < 0 ? budget < price : budget > price)) budget,
  }.where((p) => p.isPositive && p != price).toList()..sort();
  return sign < 0 ? useful.reversed.toList() : useful;
}
