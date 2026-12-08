import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cashier_view_model.g.dart';

@riverpod
Stream<bool> canDiscountBelowMin(Ref ref) =>
    ref.watch(saleRepositoryProvider).watchCanDiscountBelowMin();

/// Чек, отложенный, пока покупатель думает.
@immutable
final class HeldCart {
  const new({required this.lines, required this.heldAt, this.tradeIn});

  final List<CartLine> lines;
  final TradeIn? tradeIn;
  final DateTime heldAt;

  Money get total => Money.sum(lines.map((l) => l.total), Currency.kgs);
}

@immutable
final class CashierState {
  const new({
    this.lines = const [],
    this.tradeIn,
    this.customer,
    this.debtTerms,
    this.methods = const [PaymentMethod.cash],
    this.amounts = const {},
    this.held = const [],
    this.isPosting = false,
    this.exchange,
  });

  final List<CartLine> lines;
  final TradeIn? tradeIn;

  /// Обмен: возвращаемые строки старого чека идут в зачёт этого.
  final ExchangeReturn? exchange;
  final Customer? customer;
  final DebtTerms? debtTerms;

  /// Выбранные способы оплаты по порядку. Последний получает остаток.
  final List<PaymentMethod> methods;

  /// Суммы для всех способов, кроме последнего.
  final Map<PaymentMethod, Money> amounts;
  final List<HeldCart> held;
  final bool isPosting;

  Money get goods => Money.sum(lines.map((l) => l.total), Currency.kgs);

  Money get gross => Money.sum(lines.map((l) => l.gross), Currency.kgs);

  Money get discount => gross - goods;

  Money get _afterTrade {
    final value =
        goods - (tradeIn?.valuation ?? const Money.zero(Currency.kgs));
    return value.isNegative ? const Money.zero(Currency.kgs) : value;
  }

  Money get _credit => exchange?.credit ?? const Money.zero(Currency.kgs);

  Money get toPay {
    final value = _afterTrade - _credit;
    return value.isNegative ? const Money.zero(Currency.kgs) : value;
  }

  /// Зачёт обмена больше нового чека: сдача покупателю.
  Money get change {
    final value = _credit - _afterTrade;
    return value.isNegative ? const Money.zero(Currency.kgs) : value;
  }

  /// Раскладка оплаты: последний способ — остаток.
  Map<PaymentMethod, Money> get payments {
    final result = <PaymentMethod, Money>{};
    var left = toPay;
    for (final (i, method) in methods.indexed) {
      if (i == methods.length - 1) {
        result[method] = left;
      } else {
        final amount = amounts[method] ?? const Money.zero(Currency.kgs);
        result[method] = amount;
        left = left - amount;
      }
    }
    return result;
  }

  bool get hasDebt => methods.contains(PaymentMethod.debt);

  CashierState copyWith({
    List<CartLine>? lines,
    TradeIn? tradeIn,
    bool clearTradeIn = false,
    Customer? customer,
    bool clearCustomer = false,
    DebtTerms? debtTerms,
    List<PaymentMethod>? methods,
    Map<PaymentMethod, Money>? amounts,
    List<HeldCart>? held,
    bool? isPosting,
    ExchangeReturn? exchange,
    bool clearExchange = false,
  }) => CashierState(
    exchange: clearExchange ? null : exchange ?? this.exchange,
    lines: lines ?? this.lines,
    tradeIn: clearTradeIn ? null : tradeIn ?? this.tradeIn,
    customer: clearCustomer ? null : customer ?? this.customer,
    debtTerms: debtTerms ?? this.debtTerms,
    methods: methods ?? this.methods,
    amounts: amounts ?? this.amounts,
    held: held ?? this.held,
    isPosting: isPosting ?? this.isPosting,
  );
}

/// Что произошло после скана в кассе.
enum CashierScan { added, pickUnit, notFound, notOnHand, alreadyInCart }

/// Итог проведённой продажи для экрана «Готово».
@immutable
final class CompletedSale {
  const new({required this.id, required this.draft, required this.completedAt});

  final String id;
  final SaleDraft draft;
  final DateTime completedAt;
}

/// Касса: чек живёт, пока открыто приложение, и переживает переход
/// между вкладками.
@Riverpod(keepAlive: true)
class CashierViewModel extends _$CashierViewModel {
  @override
  CashierState build() => const CashierState();

  /// Скан или ввод кода. Для модели телефона без IMEI экран показывает
  /// выбор единицы — [CashierScan.pickUnit] и модель.
  Future<(CashierScan, StockVariant?)> onCode(String code) async {
    final match = await ref.read(stockRepositoryProvider).lookup(code);
    if (!ref.mounted) return (CashierScan.notFound, null);
    final location = ref.read(currentLocationProvider);
    switch (match) {
      case VariantMatch(:final variant) when variant.isSerial:
        return (CashierScan.pickUnit, variant);
      case VariantMatch(:final variant):
        addVariant(variant);
        return (CashierScan.added, variant);
      case UnitMatch(:final unit)
          when unit.status == UnitStatus.inStock &&
              (location == null || unit.locationId == location.id):
        return (
          addUnit(unit.variant, unit.id, unit.imei1)
              ? CashierScan.added
              : CashierScan.alreadyInCart,
          unit.variant,
        );
      case UnitMatch(:final unit):
        return (CashierScan.notOnHand, unit.variant);
      case NewImei():
        return (CashierScan.notOnHand, null);
      case UnknownCode():
        return (CashierScan.notFound, null);
    }
  }

  void addVariant(StockVariant variant) {
    final line = CartLine(variant: variant, unitPrice: variant.salePrice);
    final index = state.lines.indexWhere(line.sameItem);
    final lines = [...state.lines];
    if (index >= 0) {
      lines[index] = lines[index].copyWith(qty: lines[index].qty + 1);
    } else {
      lines.add(line);
    }
    state = state.copyWith(lines: lines);
  }

  /// `false` — этот телефон уже в чеке.
  bool addUnit(StockVariant variant, String unitId, String? imei) {
    if (state.lines.any((l) => l.unitId == unitId)) return false;
    state = state.copyWith(
      lines: [
        ...state.lines,
        CartLine(
          variant: variant,
          unitPrice: variant.salePrice,
          unitId: unitId,
          imei: imei,
        ),
      ],
    );
    return true;
  }

  void setQty(int index, int qty) {
    if (qty < 1) return removeLine(index);
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(qty: qty, clearDiscount: true);
    state = state.copyWith(lines: lines);
  }

  /// Цена строки за всё количество после скидки.
  void setLineTotal(int index, Money total) {
    final lines = [...state.lines];
    final line = lines[index];
    final discount = line.gross - total;
    lines[index] = discount.isPositive
        ? line.copyWith(discount: discount)
        : line.copyWith(clearDiscount: true);
    state = state.copyWith(lines: lines);
  }

  /// Скидка [percent] % от розницы на все строки чека; 0 — снять скидки.
  /// Цена за штуку округляется до целых сомов. Без права продавать ниже
  /// минимальной цена не опускается ниже неё. Возвращает `true`, если
  /// хотя бы одна строка упёрлась в минимум.
  bool discountAll(int percent, {required bool canGoBelowMin}) {
    var clamped = false;
    final lines = <CartLine>[];
    for (final line in state.lines) {
      final (next, hit) = line.withPercentDiscount(
        percent,
        canGoBelowMin: canGoBelowMin,
      );
      lines.add(next);
      clamped |= hit;
    }
    state = state.copyWith(lines: lines);
    return clamped;
  }

  void removeLine(int index) {
    final lines = [...state.lines]..removeAt(index);
    state = state.copyWith(lines: lines);
  }

  void setTradeIn(TradeIn tradeIn) => state = state.copyWith(tradeIn: tradeIn);

  void clearTradeIn() => state = state.copyWith(clearTradeIn: true);

  void setCustomer(Customer? customer) => state = customer == null
      ? state.copyWith(clearCustomer: true)
      : state.copyWith(customer: customer);

  void setDebtTerms(DebtTerms terms) =>
      state = state.copyWith(debtTerms: terms);

  void toggleMethod(PaymentMethod method) {
    final methods = [...state.methods];
    if (methods.contains(method)) {
      if (methods.length == 1) return;
      methods.remove(method);
    } else {
      methods.add(method);
    }
    final amounts = {...state.amounts}..remove(methods.last);
    // Новый способ встаёт последним и забирает остаток.
    state = state.copyWith(methods: methods, amounts: amounts);
  }

  void setAmount(PaymentMethod method, Money amount) =>
      state = state.copyWith(amounts: {...state.amounts, method: amount});

  /// Отложить чек и начать новый.
  void hold() {
    // Обмен привязан к старому чеку: его не откладывают, а доводят.
    if (state.lines.isEmpty || state.exchange != null) return;
    state = CashierState(
      held: [
        ...state.held,
        HeldCart(
          lines: state.lines,
          tradeIn: state.tradeIn,
          heldAt: DateTime.now(),
        ),
      ],
    );
  }

  /// Вернуть отложенный чек. Текущий, если не пустой, откладывается.
  void resume(int index) {
    final held = [...state.held];
    final cart = held.removeAt(index);
    if (state.lines.isNotEmpty) {
      held.add(
        HeldCart(
          lines: state.lines,
          tradeIn: state.tradeIn,
          heldAt: DateTime.now(),
        ),
      );
    }
    state = CashierState(lines: cart.lines, tradeIn: cart.tradeIn, held: held);
  }

  /// Начать обмен: текущий чек откладывается, касса открывается пустой
  /// с зачётом возвращаемых строк.
  void startExchange(ExchangeReturn exchange) {
    hold();
    state = CashierState(held: state.held, exchange: exchange);
  }

  void cancelExchange() => state = state.copyWith(clearExchange: true);

  void clear() => state = CashierState(held: state.held);

  Result<SaleDraft, SaleFailure> draft({required bool allowBelowMin}) =>
      SaleDraft.create(
        lines: state.lines,
        payments: state.payments,
        allowBelowMin: allowBelowMin,
        tradeIn: state.tradeIn,
        customer: state.customer,
        debtTerms: state.debtTerms,
        exchange: state.exchange,
      );

  Future<Result<CompletedSale, SaleFailure>> complete() async {
    if (state.isPosting) return const Err(CartEmpty());
    final location = ref.read(currentLocationProvider);
    if (location == null) return const Err(SaleNoLocation());
    final allow = await ref
        .read(saleRepositoryProvider)
        .watchCanDiscountBelowMin()
        .first;
    if (!ref.mounted) return const Err(CartEmpty());
    final checked = draft(allowBelowMin: allow);
    final SaleDraft sale;
    switch (checked) {
      case Ok(:final value):
        sale = value;
      case Err(:final failure):
        return Err(failure);
    }
    state = state.copyWith(isPosting: true);
    final result = await ref
        .read(saleRepositoryProvider)
        .completeSale(location, sale);
    if (!ref.mounted) return const Err(CartEmpty());
    switch (result) {
      case Ok(:final value):
        state = CashierState(held: state.held);
        return Ok(
          CompletedSale(id: value, draft: sale, completedAt: DateTime.now()),
        );
      case Err(:final failure):
        state = state.copyWith(isPosting: false);
        return Err(failure);
    }
  }

  /// Можно ли вернуть продажу одним касанием сразу после проведения.
  /// Trade-in и обмен двигают ещё и другой товар: такие возвращают через
  /// историю чеков, осознанно.
  static bool canUndo(CompletedSale sale) =>
      sale.draft.tradeIn == null && sale.draft.exchange == null;

  /// «Вернуть»: полный возврат только что проведённой продажи и тот же чек
  /// обратно в кассу, чтобы исправить ошибку. Возврат — обычный документ,
  /// в журнале видно и продажу, и возврат.
  Future<Result<Money, ShiftFailure>> undo(CompletedSale sale) async {
    final shifts = ref.read(shiftRepositoryProvider);
    final record = await shifts.watchSale(sale.id).first;
    if (record == null) return const Err(RefundEmpty());
    final method =
        sale.draft.payments.keys
            .where((m) => m != PaymentMethod.debt)
            .firstOrNull ??
        PaymentMethod.cash;
    final result = await shifts.refund(record, {
      for (final line in record.lines)
        if (line.refundableQty > 0) line.id: line.refundableQty,
    }, method);
    if (!ref.mounted) return result;
    if (result.isOk && state.lines.isEmpty) {
      final draft = sale.draft;
      state = CashierState(
        lines: draft.lines,
        customer: draft.customer,
        debtTerms: draft.debtTerms,
        methods: draft.payments.keys.toList(),
        held: state.held,
      );
    }
    return result;
  }
}
