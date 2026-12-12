import 'dart:async';

import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/cart_store.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cashier_view_model.g.dart';

@riverpod
Stream<bool> canDiscountBelowMin(Ref ref) =>
    ref.watch(saleRepositoryProvider).watchCanDiscountBelowMin();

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

/// Отложенные чеки, срок которых вышел: помощник скажет о них один раз.
@Riverpod(keepAlive: true)
class ExpiredHolds extends _$ExpiredHolds {
  @override
  List<HeldCart> build() => const [];

  void add(List<HeldCart> carts) => state = [...state, ...carts];

  void clear() => state = const [];
}

/// Касса: чек переживает переход между вкладками и закрытие приложения.
@Riverpod(keepAlive: true)
class CashierViewModel extends _$CashierViewModel {
  /// Черновик уже прочитан. До этого не пишем: затёрли бы его пустым чеком.
  bool _restored = false;
  Timer? _expiry;

  @override
  CashierState build() {
    final store = ref.watch(cartStoreProvider);
    _restored = false;
    ref.onDispose(() => _expiry?.cancel());
    listenSelf((previous, next) {
      if (previous?.held != next.held) _expireHeld(next.held);
      if (_restored &&
          !next.isPosting &&
          (previous?.lines != next.lines ||
              previous?.tradeIn != next.tradeIn ||
              previous?.customer != next.customer ||
              previous?.held != next.held)) {
        unawaited(_save(store, next));
      }
    });
    unawaited(_restore(store));
    return const CashierState();
  }

  Future<void> _save(CartStore store, CashierState value) => store.save(
    SavedCarts(
      // Обмен привязан к открытому старому чеку: его начинают заново.
      current: value.lines.isEmpty || value.exchange != null
          ? null
          : HeldCart(
              lines: value.lines,
              tradeIn: value.tradeIn,
              customer: value.customer,
              heldAt: DateTime.now(),
            ),
      held: value.held,
    ),
  );

  Future<void> _restore(CartStore store) async {
    final saved = await store.load();
    if (!ref.mounted) return;
    _restored = true;
    final current = saved.current;
    // Пока читали, продавец мог начать новый чек: старый уходит в
    // отложенные, ничего не теряется.
    final busy = state.lines.isNotEmpty || state.exchange != null;
    if (current == null && saved.held.isEmpty) {
      if (busy) await _save(store, state);
      return;
    }
    final held = [...saved.held, if (busy) ?current, ...state.held];
    state = busy || current == null
        ? state.copyWith(held: held)
        : CashierState(
            lines: current.lines,
            tradeIn: current.tradeIn,
            customer: current.customer,
            held: held,
          );
  }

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

  /// Один способ на весь чек.
  void selectMethod(PaymentMethod method) =>
      state = state.copyWith(methods: [method], amounts: const {});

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
          customer: state.customer,
          heldAt: DateTime.now(),
        ),
      ],
    );
  }

  /// Отложить один товар клиенту, не трогая открытый чек.
  /// С [until] чек сам уберётся, если клиент не придёт.
  HeldCart holdItem(
    StockVariant variant, {
    String? unitId,
    String? imei,
    Customer? customer,
    DateTime? until,
  }) {
    final cart = HeldCart(
      lines: [
        CartLine(
          variant: variant,
          unitPrice: variant.salePrice,
          unitId: unitId,
          imei: imei,
        ),
      ],
      customer: customer,
      heldAt: DateTime.now(),
      until: until,
    );
    state = state.copyWith(held: [...state.held, cart]);
    return cart;
  }

  /// Отменить бронь: отложенный чек больше не нужен.
  void releaseHeld(HeldCart cart) => state = state.copyWith(
    held: [
      for (final h in state.held)
        if (!identical(h, cart)) h,
    ],
  );

  /// Убирает чеки, чей срок вышел, и ставит будильник на ближайший.
  void _expireHeld(List<HeldCart> held) {
    _expiry?.cancel();
    final now = DateTime.now();
    final late = [
      for (final h in held)
        if (h.until case final until? when !until.isAfter(now)) h,
    ];
    if (late.isNotEmpty) {
      ref.read(expiredHoldsProvider.notifier).add(late);
      state = state.copyWith(
        held: [
          for (final h in held)
            if (!late.contains(h)) h,
        ],
      );
      return;
    }
    final next = [for (final h in held) ?h.until]..sort();
    if (next.isEmpty) return;
    _expiry = Timer(next.first.difference(now), () {
      if (ref.mounted) _expireHeld(state.held);
    });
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
          customer: state.customer,
          heldAt: DateTime.now(),
        ),
      );
    }
    state = CashierState(
      lines: cart.lines,
      tradeIn: cart.tradeIn,
      customer: cart.customer,
      held: held,
    );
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
