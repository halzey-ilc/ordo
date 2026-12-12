import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/domain/cart.dart';

/// Чек, отложенный, пока покупатель думает.
@immutable
final class HeldCart {
  const new({
    required this.lines,
    required this.heldAt,
    this.tradeIn,
    this.customer,
    this.until,
  });

  final List<CartLine> lines;
  final TradeIn? tradeIn;

  /// Для кого отложено.
  final Customer? customer;
  final DateTime heldAt;

  /// До какого времени ждём клиента; потом чек убирается сам.
  /// `null` — лежит, пока не откроют.
  final DateTime? until;

  Money get total => Money.sum(lines.map((l) => l.total), Currency.kgs);
}

/// Непроведённые чеки кассы: открытый и отложенные.
@immutable
final class SavedCarts {
  const new({this.current, this.held = const []});

  final HeldCart? current;
  final List<HeldCart> held;
}

/// Черновики кассы на устройстве. Телефон могут выключить, а систему —
/// выгрузить приложение: отложенный покупателю чек должен дождаться его.
abstract interface class CartStore {
  Future<SavedCarts> load();

  Future<void> save(SavedCarts carts);
}
