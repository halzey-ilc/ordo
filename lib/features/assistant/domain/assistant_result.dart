import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/fines/domain/fine.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/stock/domain/stock.dart';

/// Товар с полки: для телефона — конкретный экземпляр с IMEI.
@immutable
final class ShelfItem {
  const new({required this.variant, required this.qty, this.unitId, this.imei});

  final StockVariant variant;
  final int qty;
  final String? unitId;
  final String? imei;
}

/// Строка заказа поставщику: что, сколько и на сколько дней хватит остатка.
typedef OrderLine = ({String name, int qty, int daysLeft});

/// Сделанный шаг поручения: человек видит, что именно сделано.
sealed class AssistantStep {
  const new();
}

final class FoundStep extends AssistantStep {
  const new(this.count, this.place);

  final int count;
  final String place;
}

final class HeldStep extends AssistantStep {
  const new(this.until);

  final DateTime until;
}

final class MessageStep extends AssistantStep {
  const new();
}

final class CashStep extends AssistantStep {
  const new();
}

final class DebtsStep extends AssistantStep {
  const new();
}

final class CountedStep extends AssistantStep {
  const new();
}

final class StockStep extends AssistantStep {
  const new();
}

/// Чем закончилось поручение.
@immutable
sealed class AssistantResult {
  const new();
}

/// Нашлись товары. [sell] — по касанию товар уходит в чек.
final class ShelfResult extends AssistantResult {
  const new(this.items, {required this.sell});

  final List<ShelfItem> items;
  final bool sell;
}

/// Нашлось, что отложить клиенту: осталось выбрать экземпляр.
final class HoldResult extends AssistantResult {
  const new(this.items, {required this.place, this.customer});

  final List<ShelfItem> items;
  final String place;

  /// `null` — клиента не назвали или его нет в базе.
  final Customer? customer;
}

/// Отложено: чек в кассе, остался текст клиенту.
final class HeldResult extends AssistantResult {
  const new(
    this.item, {
    required this.place,
    required this.until,
    this.customer,
  });

  final ShelfItem item;
  final String place;
  final DateTime until;
  final Customer? customer;
}

/// Разбор периода: что дало выручку и что заказать.
final class ReviewResult extends AssistantResult {
  const new(
    this.stats, {
    required this.days,
    this.best,
    this.orders = const [],
    this.stale = const [],
    this.offer,
  });

  final SalesStats stats;
  final int days;

  /// Лидер выручки и его доля в процентах.
  final ({String name, int percent})? best;

  /// Что заказать, самое срочное первым. В обычном режиме одна позиция.
  final List<OrderLine> orders;

  /// Что лежит больше месяца: считаем только в «Турбо».
  final List<String> stale;

  /// Что предложить клиентам: ходовой товар, который есть на складе.
  final ({String name, Money price})? offer;
}

/// Что заказать поставщику.
final class OrderResult extends AssistantResult {
  const new(this.lines);

  final List<OrderLine> lines;
}

final class RevenueResult extends AssistantResult {
  const new(this.stats, {required this.days});

  final SalesStats stats;
  final int days;
}

final class DebtsResult extends AssistantResult {
  const new(this.debts);

  /// Сначала просроченные, затем по сроку.
  final List<DebtSummary> debts;
}

/// Действующие штрафы с начала месяца.
final class FinesResult extends AssistantResult {
  const new(this.fines);

  final List<Fine> fines;
}

/// Открыть раздел: экран делает это сразу.
final class OpenResult extends AssistantResult {
  const new(this.section);

  final AssistantSection section;
}

final class CheckupResult extends AssistantResult {
  const new(this.checkup);

  final AssistantCheckup checkup;
}

/// Подготовлено, но не записано: ждёт «да».
final class ConfirmResult extends AssistantResult {
  const new(this.change);

  final AssistantChange change;
}

/// Записано после «да».
final class ChangedResult extends AssistantResult {
  const new();
}

/// Уценивать нечего.
final class NothingStaleResult extends AssistantResult {
  const new();
}

/// Такое поручение выполняет «Турбо».
final class TurboOnlyResult extends AssistantResult {
  const new();
}

/// Действие владельца или администратора.
final class NotAllowedResult extends AssistantResult {
  const new();
}

final class ReceiptResult extends AssistantResult {
  const new();
}

final class NotFoundResult extends AssistantResult {
  const new(this.query);

  final String query;
}

final class UnknownResult extends AssistantResult {
  const new();
}

/// Магазин ещё не выбран или данные не загрузились.
final class NotReadyResult extends AssistantResult {
  const new();
}
