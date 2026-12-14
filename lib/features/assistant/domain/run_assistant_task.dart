import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/domain/assistant_task.dart';
import 'package:ordo/features/catalog/domain/catalog_repository.dart';
import 'package:ordo/features/catalog/domain/price_edit.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';
import 'package:ordo/features/fines/domain/fine_repository.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_repository.dart';

/// Выполняет поручение по локальной базе. Ничего не продаёт, не отправляет и
/// не меняет: последнее слово всегда за человеком. Цены и расходы пишет
/// только [apply], после «да».
class RunAssistantTask {
  const new({
    required this.stock,
    required this.sales,
    required this.fines,
    required this.catalog,
    required this.shifts,
    required this.now,
  });

  final StockRepository stock;
  final SaleRepository sales;
  final FineRepository fines;
  final CatalogRepository catalog;
  final ShiftRepository shifts;
  final DateTime Function() now;

  /// Больше строк на экране телефона не прочитать.
  static const _limit = 6;

  Future<AssistantResult> call(
    AssistantTask task,
    WorkLocation? location, {
    void Function(AssistantStep step)? onStep,
    bool turbo = false,
    bool manager = false,
  }) async => switch (task) {
    _ when task.needsTurbo && !turbo => const TurboOnlyResult(),
    CheckupTask() ||
    PriceTask() ||
    StalePriceTask() when !manager => const NotAllowedResult(),
    OpenTask(:final section) => OpenResult(section),
    CheckupTask() => await _checkup(location, onStep),
    ExpenseTask(:final amount, :final category) => ConfirmResult(
      ExpenseChange(category: category, amount: amount),
    ),
    PriceTask(:final query, :final price) => await _price(query, price),
    StalePriceTask(:final percent) => await _stale(percent),
    SellTask(:final query) => await _shelf(query, location, onStep, sell: true),
    FindTask(:final query) => await _shelf(
      query,
      location,
      onStep,
      sell: false,
    ),
    HoldTask(:final query) => await _hold(query, location, onStep),
    RevenueTask(:final days) when days > 1 => await _review(
      days,
      onStep,
      turbo: turbo,
    ),
    OrderTask() => OrderResult(await orders()),
    RevenueTask(:final days) => await _revenue(days),
    DebtsTask() => await _debts(),
    FinesTask() => await _fines(location),
    ReceiptTask() => const ReceiptResult(),
    UnknownTask() => const UnknownResult(),
  };

  /// Записывает то, что человек подтвердил.
  Future<AssistantResult> apply(
    AssistantChange change,
    WorkLocation? location,
  ) async {
    switch (change) {
      case ExpenseChange(:final category, :final amount, :final note):
        if (location == null) return const NotReadyResult();
        final saved = await shifts.addExpense(
          location,
          category,
          amount,
          note: note,
        );
        return saved.isOk ? const ChangedResult() : const NotReadyResult();
      case PriceChange(:final edits):
        final saved = await catalog.setPrices(edits);
        return switch (saved) {
          Ok() => const ChangedResult(),
          Err(failure: CatalogNotAllowed()) => const NotAllowedResult(),
          Err() => const NotReadyResult(),
        };
    }
  }

  Future<AssistantResult> _checkup(
    WorkLocation? location,
    void Function(AssistantStep step)? onStep,
  ) async {
    if (location == null) return const NotReadyResult();
    final at = now();
    final cashOk = await shifts
        .watchLastCheck(location.id, DateTime(at.year, at.month, at.day - 1))
        .first;
    final alerts = await sales.watchAlerts().first;
    onStep?.call(const CashStep());
    final late = [
      for (final d in await sales.watchDebts().first)
        if (d.overdue(at)) d,
    ];
    onStep?.call(const DebtsStep());
    final products = await catalog.watchProducts().first;
    final pace = await catalog.watchStockPace().first;
    onStep?.call(const StockStep());
    return CheckupResult(
      AssistantCheckup(
        cashOk: cashOk,
        alerts: alerts.length,
        overdue: late.length,
        overdueSum: Money.sum(late.map((d) => d.rest), Currency.kgs),
        runningOut: pace.runningOut(products).length,
        stale: products.where((p) => p.isStale(at)).length,
      ),
    );
  }

  Future<AssistantResult> _price(String query, Money price) async {
    final edits = [
      for (final v in await stock.searchVariants(query))
        if (v.salePrice.currency == price.currency && v.salePrice != price)
          PriceEdit(
            variantId: v.variantId,
            title: v.title,
            from: v.salePrice,
            to: price,
          ),
    ];
    // Слишком общий запрос: цену десяткам товаров разом не ставим.
    return edits.isEmpty || edits.length > _limit
        ? NotFoundResult(query)
        : ConfirmResult(PriceChange(edits));
  }

  /// Уценка вариантов, чьи телефоны лежат больше месяца. Ниже минимальной
  /// цены не опускаем: её задал владелец.
  Future<AssistantResult> _stale(int percent) async {
    final at = now();
    final products = await catalog.watchProducts().first;
    final ids = <String>{};
    for (final p in products.where((p) => p.isStale(at))) {
      final shelf = await catalog.watchProductStock(p.id).first;
      ids.addAll([
        for (final u in shelf.units)
          if (at.difference(u.receivedAt).inDays >= CatalogProduct.staleDays)
            u.variantId,
      ]);
    }
    final edits = <PriceEdit>[];
    for (final v in await stock.searchVariants('')) {
      if (!ids.contains(v.variantId)) continue;
      final to = discounted(v.salePrice, percent, v.minPrice);
      if (to < v.salePrice) {
        edits.add(
          PriceEdit(
            variantId: v.variantId,
            title: v.title,
            from: v.salePrice,
            to: to,
          ),
        );
      }
    }
    return edits.isEmpty
        ? const NothingStaleResult()
        : ConfirmResult(PriceChange(edits));
  }

  /// Цена со скидкой, круглая до сотни, но не ниже [floor].
  static Money discounted(Money price, int percent, Money floor) {
    const hundred = 10000;
    final raw = price.amountMinor * (100 - percent) ~/ 100;
    final round = Money(raw ~/ hundred * hundred, price.currency);
    return round < floor ? floor : round;
  }

  Future<AssistantResult> _shelf(
    String query,
    WorkLocation? location,
    void Function(AssistantStep step)? onStep, {
    required bool sell,
  }) async {
    if (location == null) return const NotReadyResult();
    final variants = await stock.searchVariants(query);
    if (variants.isEmpty) return NotFoundResult(query);
    final items = <ShelfItem>[];
    for (final variant in variants) {
      if (items.length >= _limit) break;
      if (sell && variant.isSerial) {
        final units = await sales.unitsOnHand(location.id, variant.variantId);
        items.addAll([
          for (final unit in units)
            ShelfItem(
              variant: variant,
              qty: 1,
              unitId: unit.id,
              imei: unit.imei,
            ),
        ]);
      } else {
        final qty = await stock.watchQty(location.id, variant.variantId).first;
        if (!sell || qty > 0) items.add(ShelfItem(variant: variant, qty: qty));
      }
    }
    if (items.isEmpty) return NotFoundResult(query);
    onStep?.call(FoundStep(items.length, location.name));
    // В наличии — выше: за этим обычно и спрашивают.
    if (!sell) items.sort((a, b) => b.qty.compareTo(a.qty));
    return ShelfResult(items.take(_limit).toList(), sell: sell);
  }

  /// Имя клиента отделяем каталогом: если фраза целиком не товар, последнее
  /// слово — имя. Окончание падежа отбрасываем: «Жанаре» найдёт «Жанара».
  Future<AssistantResult> _hold(
    String query,
    WorkLocation? location,
    void Function(AssistantStep step)? onStep,
  ) async {
    if (location == null) return const NotReadyResult();
    var found = await _shelf(query, location, onStep, sell: true);
    Customer? customer;
    final words = query.split(' ');
    if (found is! ShelfResult && words.length > 1) {
      final name = words.removeLast();
      found = await _shelf(words.join(' '), location, onStep, sell: true);
      if (name.length > 2) {
        final stem = name.substring(0, name.length - 1);
        final people = await sales.searchCustomers(stem);
        // Двое с похожим именем: угадывать получателя нельзя.
        if (people.length == 1) customer = people.single;
      }
    }
    return found is ShelfResult
        ? HoldResult(found.items, place: location.name, customer: customer)
        : found;
  }

  /// Что скоро кончится и сколько заказать, самое срочное первым.
  Future<List<OrderLine>> orders() async => _orders(
    await catalog.watchStockPace().first,
    await catalog.watchProducts().first,
  );

  static List<OrderLine> _orders(
    StockPace pace,
    List<CatalogProduct> products,
  ) => [
    for (final p in pace.runningOut(products))
      (name: p.name, qty: pace.toOrder(p), daysLeft: pace.daysLeft(p) ?? 0),
  ];

  Future<AssistantResult> _review(
    int days,
    void Function(AssistantStep step)? onStep, {
    required bool turbo,
  }) async {
    final at = now();
    final from = DateTime(at.year, at.month, at.day - days + 1);
    final stats = await sales.watchStats(from: from, days: days).first;
    final leaders = await sales.watchLeaders(from: from).first;
    onStep?.call(const CountedStep());
    final products = await catalog.watchProducts().first;
    final pace = await catalog.watchStockPace().first;
    onStep?.call(const StockStep());
    final top = leaders.products.firstOrNull;
    final orders = _orders(pace, products);
    final offer = products
        .where((p) => !p.isOut && p.minPrice != null)
        .fold<CatalogProduct?>(
          null,
          (best, p) =>
              (pace.sold[p.id] ?? 0) > (pace.sold[best?.id] ?? 0) ? p : best,
        );
    return ReviewResult(
      stats,
      days: days,
      best: top == null || !stats.revenue.isPositive
          ? null
          : (
              name: top.name,
              percent:
                  top.revenue.amountMinor * 100 ~/ stats.revenue.amountMinor,
            ),
      orders: turbo ? orders : orders.take(1).toList(),
      stale: turbo
          ? [
              for (final p in products.where((p) => p.isStale(at)).take(5))
                p.name,
            ]
          : const [],
      offer: offer == null ? null : (name: offer.name, price: offer.minPrice!),
    );
  }

  Future<AssistantResult> _revenue(int days) async {
    final at = now();
    final today = DateTime(at.year, at.month, at.day);
    final stats = await sales
        .watchStats(
          from: today.subtract(Duration(days: days - 1)),
          days: days,
        )
        .first;
    return RevenueResult(stats, days: days);
  }

  Future<AssistantResult> _fines(WorkLocation? location) async {
    if (location == null) return const NotReadyResult();
    final at = now();
    final all = await fines
        .watchFines(location.orgId, from: DateTime(at.year, at.month))
        .first;
    return FinesResult([
      for (final fine in all)
        if (!fine.isCancelled) fine,
    ]);
  }

  Future<AssistantResult> _debts() async {
    final debts = [...await sales.watchDebts().first];
    final today = now();
    final far = DateTime(9999);
    debts.sort((a, b) {
      final late = (b.overdue(today) ? 1 : 0) - (a.overdue(today) ? 1 : 0);
      if (late != 0) return late;
      return (a.nextDue ?? far).compareTo(b.nextDue ?? far);
    });
    return DebtsResult(debts);
  }
}
