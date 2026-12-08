import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_done_screen.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Высота тёмной полосы с камерой над чеком, без строки состояния.
const double _cameraHeight = 176;

/// Касса: камера сверху всегда наготове, чек — в шторке под ней.
/// Продажа проводится сразу, без «Вы уверены?»: на экране «Продано»
/// есть 5 секунд, чтобы её вернуть.
class CashierScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      // Верх тёмный: значки строки состояния светлые.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: OrdoColors.night,
          body: Column(
            children: [
              _CameraBar(onCode: (code) => _onCode(context, ref, code)),
              const Expanded(child: _CartSheet(onComplete: _complete)),
            ],
          ),
        ),
      );

  /// Код с камеры кассы: товар сразу в чек, телефон — с выбором экземпляра.
  Future<void> _onCode(BuildContext context, WidgetRef ref, String code) async {
    final l10n = AppLocalizations.of(context);
    final (result, variant) = await ref
        .read(cashierViewModelProvider.notifier)
        .onCode(code);
    if (!context.mounted) return;
    switch (result) {
      case CashierScan.added:
        await scanFeedback(ok: true);
        return;
      case CashierScan.pickUnit:
        await scanFeedback(ok: true);
        if (!context.mounted) return;
        await _addVariant(context, ref, variant!);
        return;
      case CashierScan.notFound:
        _toast(context, l10n.cashierNotFound);
      case CashierScan.notOnHand:
        _toast(context, l10n.cashierNotOnHand);
      case CashierScan.alreadyInCart:
        _toast(context, l10n.cashierAlreadyInCart);
    }
    await scanFeedback(ok: false);
  }

  static Future<void> _addVariant(
    BuildContext context,
    WidgetRef ref,
    StockVariant variant,
  ) async {
    final vm = ref.read(cashierViewModelProvider.notifier);
    if (!variant.isSerial) return vm.addVariant(variant);
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    final units = await ref
        .read(saleRepositoryProvider)
        .unitsOnHand(location.id, variant.variantId);
    if (!context.mounted) return;
    final taken = {
      for (final line in ref.read(cashierViewModelProvider).lines) ?line.unitId,
    };
    final free = [
      for (final u in units)
        if (!taken.contains(u.id)) u,
    ];
    if (free.isEmpty) {
      _toast(context, AppLocalizations.of(context).cashierNoUnits);
      return;
    }
    final unit = free.length == 1
        ? free.single
        : await showUnitPicker(context, variant, free);
    if (unit == null) return;
    vm.addUnit(variant, unit.id, unit.imei);
  }

  static Future<void> _complete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(cashierViewModelProvider.notifier).complete();
    if (!context.mounted) return;
    switch (result) {
      case Ok(:final value):
        await HapticFeedback.mediumImpact();
        if (!context.mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => SaleDoneScreen(sale: value),
          ),
        );
      case Err(:final failure):
        _toast(context, saleFailureText(l10n, failure));
    }
  }

  static void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
}

String paymentLabel(AppLocalizations l10n, PaymentMethod method) =>
    switch (method) {
      PaymentMethod.cash => l10n.payCash,
      PaymentMethod.mbank => l10n.payMbank,
      PaymentMethod.odengi => l10n.payOdengi,
      PaymentMethod.card => l10n.payCard,
      PaymentMethod.debt => l10n.payDebt,
    };

String saleFailureText(AppLocalizations l10n, SaleFailure failure) =>
    switch (failure) {
      CartEmpty() => l10n.saleErrorEmpty,
      PriceBelowMin(:final line) => l10n.saleErrorBelowMin(
        line.variant.title,
        line.variant.minPrice.format(),
      ),
      PaymentsMismatch(:final difference) => l10n.saleErrorMismatch(
        difference.format(),
      ),
      DebtNeedsCustomer() => l10n.saleErrorDebtCustomer,
      UnitNotAvailable() => l10n.saleErrorUnitGone,
      TradeInTooLarge() => l10n.saleErrorTradeIn,
      SaleNoLocation() => l10n.saleErrorNoLocation,
      DebtPaymentInvalid() => l10n.saleErrorDebtPayment,
    };

/// Тёмная полоса сверху: смена, отложенные чеки, закрыть — и живая камера
/// с узкой рамкой под штрихкод или IMEI.
class _CameraBar extends ConsumerWidget {
  const new({required this.onCode});

  final Future<void> Function(String code) onCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final held = ref.watch(cashierViewModelProvider.select((s) => s.held));
    final shift = ref.watch(currentShiftProvider);
    // Камеру держит только видимая касса: шторки и экраны поверх неё
    // (trade-in, скан IMEI) открывают свою.
    final visible = ModalRoute.of(context)?.isCurrent ?? true;
    final shiftLabel = switch (shift) {
      AsyncData(value: final s?) => l10n.shiftOpenSince(
        MaterialLocalizations.of(context)
            .formatTimeOfDay(TimeOfDay.fromDateTime(s.openedAt.toLocal())),
      ),
      AsyncData(value: null) => l10n.shiftClosed,
      _ => '',
    };
    return SizedBox(
      height: top + _cameraHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (visible)
            Padding(
              padding: EdgeInsets.only(top: top + 48, bottom: 24),
              child: CodeScanner(
                onCode: onCode,
                frame: const Size(250, 64),
                showTorch: false,
              ),
            ),
          Positioned(
            left: OrdoSpacing.lg,
            right: OrdoSpacing.sm,
            top: top + OrdoSpacing.xs,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GestureDetector(
                      onTap: shift is AsyncData<Shift?> && shift.value == null
                          ? () => openShiftFlow(context, ref)
                          : null,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.only(left: 5, right: 14),
                        decoration: const BoxDecoration(
                          color: Color(0x24FFFFFF),
                          borderRadius: OrdoRadii.pillAll,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: OrdoColors.accent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.point_of_sale,
                                size: 16,
                                color: OrdoColors.graphite,
                              ),
                            ),
                            const SizedBox(width: OrdoSpacing.sm),
                            Flexible(
                              child: Text(
                                shiftLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrdoTypography.label.copyWith(
                                  color: OrdoColors.onGraphite,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (held.isNotEmpty)
                  OrdoCircleButton(
                    dark: true,
                    icon: Icons.pending_actions_outlined,
                    semanticLabel: l10n.cashierHeld,
                    badge: OrdoCounter(held.length, accent: true),
                    onPressed: () async {
                      final index = await showHeldCarts(context);
                      if (index != null) {
                        ref
                            .read(cashierViewModelProvider.notifier)
                            .resume(index);
                      }
                    },
                  ),
                OrdoCircleButton(
                  dark: true,
                  icon: Icons.receipt_long_outlined,
                  semanticLabel: l10n.salesHistory,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SalesHistoryScreen(),
                    ),
                  ),
                ),
                OrdoCircleButton(
                  dark: true,
                  icon: Icons.close,
                  semanticLabel: l10n.cashierClose,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: OrdoSpacing.xs,
            child: Text(
              l10n.cashierAim,
              textAlign: TextAlign.center,
              style: OrdoTypography.footnote.copyWith(
                color: OrdoColors.mutedOnDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Шторка с чеком: сумма, позиции, оплата, быстрые действия и «Провести».
class _CartSheet extends ConsumerWidget {
  const new({required this.onComplete});

  final Future<void> Function(BuildContext, WidgetRef) onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(cashierViewModelProvider);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final count = state.lines.fold(0, (n, l) => n + l.qty);
    return Container(
      decoration: const BoxDecoration(
        color: OrdoColors.background,
        borderRadius: OrdoRadii.sheetTop,
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 5,
            margin: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(
              color: OrdoColors.border,
              borderRadius: BorderRadius.all(Radius.circular(3)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.lg,
              OrdoSpacing.sm,
              OrdoSpacing.lg,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    l10n.cashierLinesCount(count),
                    style: OrdoTypography.subhead.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
                Semantics(
                  label: '${l10n.cashierToPay} ${state.toPay.format()}',
                  excludeSemantics: true,
                  child: Text(
                    state.toPay.format(),
                    style: OrdoTypography.amountMedium,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(
                top: OrdoSpacing.sm,
                bottom: OrdoSpacing.md,
              ),
              children: [
                if (state.exchange case final exchange?)
                  _Banner(
                    icon: Icons.swap_horiz,
                    title: l10n.exchangeBanner(
                      exchange.credit.format(),
                      exchange.count,
                    ),
                    subtitle: state.change.isPositive
                        ? l10n.exchangeChange(state.change.format())
                        : l10n.exchangeHint,
                    action: l10n.commonCancel,
                    onAction: vm.cancelExchange,
                  ),
                if (ref.watch(currentShiftProvider) case AsyncData(value: null))
                  _Banner(
                    icon: Icons.lock_clock_outlined,
                    title: l10n.shiftClosedCashier,
                    action: l10n.shiftOpen,
                    onAction: () => openShiftFlow(context, ref),
                  ),
                if (state.lines.isEmpty && state.tradeIn == null)
                  OrdoEmptyState(
                    icon: Icons.qr_code_scanner,
                    title: l10n.cashierEmpty,
                  )
                else
                  OrdoGroup(
                    children: [
                      for (final (i, line) in state.lines.indexed)
                        _LineTile(
                          line: line,
                          onTap: () => showLineEditor(context, i),
                          onRemove: () => vm.removeLine(i),
                        ),
                      if (state.tradeIn case final trade?)
                        _TradeInTile(trade: trade, onRemove: vm.clearTradeIn),
                      if (state.discount.isPositive)
                        OrdoRow(
                          title: l10n.cashierDiscountChip,
                          trailing: Text(
                            (-state.discount).format(),
                            style: OrdoTypography.callout.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                          onTap: () => showCartDiscountSheet(context),
                        ),
                    ],
                  ),
                if (state.lines.isNotEmpty) _Payment(state: state),
                if (state.hasDebt)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrdoSpacing.lg,
                      OrdoSpacing.md,
                      OrdoSpacing.lg,
                      0,
                    ),
                    child: _DebtCard(state: state),
                  ),
              ],
            ),
          ),
          _QuickActions(state: state),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.lg,
                OrdoSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SearchPill(
                      onTap: () async {
                        final variant = await showVariantPicker(context);
                        if (variant == null || !context.mounted) return;
                        await CashierScreen._addVariant(context, ref, variant);
                      },
                    ),
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  OrdoButton(
                    label: l10n.cashierSubmit,
                    expand: false,
                    loading: state.isPosting,
                    onPressed: state.lines.isEmpty
                        ? null
                        : () => onComplete(context, ref),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Строка-предупреждение над чеком: обмен, смена не открыта.
class _Banner extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.action,
    required this.onAction,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
    child: OrdoGroup(
      children: [
        OrdoRow(
          leading: OrdoIconTile(
            icon,
            color: OrdoColors.offlineContainer,
            iconColor: OrdoColors.offline,
          ),
          title: title,
          subtitle: subtitle,
          trailing: OrdoButton.small(label: action, onPressed: onAction),
        ),
      ],
    ),
  );
}

/// Чипы над поиском: скидка, долг, клиент, trade-in, отложить.
class _QuickActions extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final empty = state.lines.isEmpty;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        children: [
          for (final (label, selected, onTap) in [
            (
              l10n.cashierDiscountChip,
              state.discount.isPositive,
              empty ? null : () => showCartDiscountSheet(context),
            ),
            (
              l10n.cashierDebtChip,
              state.methods.contains(PaymentMethod.debt),
              empty ? null : () => vm.toggleMethod(PaymentMethod.debt),
            ),
            (
              l10n.cashierCustomerChip,
              state.customer != null,
              () async {
                final picked = await showCustomerSheet(context, state.customer);
                if (picked != null) vm.setCustomer(picked);
              },
            ),
            (
              l10n.cashierTradeInChip,
              state.tradeIn != null,
              () async {
                final trade = await showTradeInSheet(context, state.tradeIn);
                if (trade != null) vm.setTradeIn(trade);
              },
            ),
            (l10n.cashierHold, false, empty ? null : vm.hold),
          ])
            Padding(
              padding: const EdgeInsets.only(right: OrdoSpacing.sm),
              child: OrdoChip(
                label: label,
                selected: selected,
                onSelected: onTap == null ? null : (_) => onTap(),
              ),
            ),
        ],
      ),
    );
  }
}

/// Поиск товара по названию, штрихкоду или IMEI.
class _SearchPill extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      onPressed: onTap,
      semanticLabel: l10n.cashierSearch,
      child: Container(
        height: OrdoSizes.control,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: const BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: OrdoColors.muted),
            const SizedBox(width: OrdoSpacing.sm),
            Expanded(
              child: Text(
                l10n.cashierActionHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Оплата: способы чипами, при двух способах — полоса с разделителем,
/// который тянут пальцем; суммы пересчитываются до сома сами.
class _Payment extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final two = state.methods.length == 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrdoSectionHeader(
          two ? l10n.cashierPayDrag : l10n.cashierPayment,
          trailing: Text(
            l10n.cashierChange(state.change.format()),
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
            children: [
              for (final method in PaymentMethod.values)
                if (method != PaymentMethod.debt ||
                    state.methods.contains(method))
                  Padding(
                    padding: const EdgeInsets.only(right: OrdoSpacing.sm),
                    child: OrdoChip(
                      label: paymentLabel(l10n, method),
                      selected: state.methods.contains(method),
                      onSelected: (_) => vm.toggleMethod(method),
                    ),
                  ),
            ],
          ),
        ),
        if (two)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.lg,
              OrdoSpacing.sm,
              OrdoSpacing.lg,
              0,
            ),
            child: _SplitSlider(state: state),
          )
        else if (state.methods.length > 2)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.lg,
              OrdoSpacing.sm,
              OrdoSpacing.lg,
              0,
            ),
            child: _Splits(state: state),
          ),
      ],
    );
  }
}

/// Полоса из двух способов оплаты с шафрановым разделителем.
class _SplitSlider extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  static const double _height = 52;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final first = state.methods.first;
    final second = state.methods.last;
    final total = state.toPay.amountMinor;
    final firstAmount = state.payments[first]!;
    final secondAmount = state.payments[second]!;
    final share = total <= 0
        ? 0.5
        : (firstAmount.amountMinor / total).clamp(0.0, 1.0);

    void setShare(double value) {
      // До сома: тыйыны при делении оплаты никому не нужны.
      final som = (total * value.clamp(0.0, 1.0) / 100).round();
      vm.setAmount(first, Money(som * 100, Currency.kgs));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void drag(Offset local) => setShare(local.dx / width);
        return Semantics(
          slider: true,
          label: paymentLabel(l10n, first),
          value: firstAmount.format(),
          increasedValue: (firstAmount + Money.major(1000, Currency.kgs))
              .format(),
          decreasedValue: (firstAmount - Money.major(1000, Currency.kgs))
              .format(),
          onIncrease: () => setShare(share + 100000 / (total == 0 ? 1 : total)),
          onDecrease: () => setShare(share - 100000 / (total == 0 ? 1 : total)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) => drag(d.localPosition),
            onHorizontalDragUpdate: (d) => drag(d.localPosition),
            onTapUp: (d) => drag(d.localPosition),
            child: SizedBox(
              height: _height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: OrdoColors.surface,
                        borderRadius: OrdoRadii.pillAll,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: width * share,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: OrdoColors.primary,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(_height / 2),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          _SplitLabel(
                            method: paymentLabel(l10n, first),
                            amount: firstAmount.format(),
                            onDark: share > 0.25,
                          ),
                          const Spacer(),
                          _SplitLabel(
                            method: paymentLabel(l10n, second),
                            amount: secondAmount.format(),
                            onDark: share > 0.75,
                            end: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: (width * share - 14).clamp(0, width - 28),
                    top: 4,
                    child: Container(
                      width: 28,
                      height: 44,
                      decoration: BoxDecoration(
                        color: OrdoColors.accent,
                        borderRadius: OrdoRadii.mdAll,
                        border: Border.all(color: OrdoColors.surface, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 2,
                        height: 14,
                        color: OrdoColors.graphite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SplitLabel extends StatelessWidget {
  const new({
    required this.method,
    required this.amount,
    required this.onDark,
    this.end = false,
  });

  final String method;
  final String amount;
  final bool onDark;
  final bool end;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        method,
        style: OrdoTypography.caption.copyWith(
          fontSize: 12,
          color: onDark ? OrdoColors.onPrimaryMuted : OrdoColors.muted,
        ),
      ),
      Text(
        amount,
        style: OrdoTypography.head.copyWith(
          color: onDark ? OrdoColors.onGraphite : OrdoColors.graphite,
        ),
      ),
    ],
  );
}

/// Строка товара в чеке. Свайп влево — убрать.
class _LineTile extends StatelessWidget {
  const new({required this.line, required this.onTap, required this.onRemove});

  final CartLine line;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imei = switch (line.imei) {
      final v? when v.length > 4 => '…${v.substring(v.length - 4)}',
      final v? => v,
      null => null,
    };
    return Dismissible(
      key: ObjectKey(line),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: OrdoSpacing.lg),
        color: OrdoColors.danger,
        child: const Icon(Icons.delete_outline, color: OrdoColors.onGraphite),
      ),
      child: OrdoRow(
        onTap: onTap,
        title: line.variant.title,
        subtitle: [
          if (imei == null)
            l10n.cashierQty(line.qty)
          else
            l10n.cashierImei(imei),
          if (line.variant.warrantyMonths case final m?) l10n.unitWarranty(m),
          if (line.belowMin) l10n.cashierBelowMin,
        ].join(' · '),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(line.total.format(), style: OrdoTypography.head),
            if (line.discount != null)
              Text(
                line.gross.format(),
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TradeInTile extends StatelessWidget {
  const new({required this.trade, required this.onRemove});

  final TradeIn trade;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = [
      l10n.conditionUsed,
      if (trade.batteryPct case final pct?) l10n.cashierBattery(pct),
      l10n.cashierToStock,
    ].join(' · ');
    return Dismissible(
      key: ObjectKey(trade),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: OrdoSpacing.lg),
        color: OrdoColors.danger,
        child: const Icon(Icons.delete_outline, color: OrdoColors.onGraphite),
      ),
      child: OrdoRow(
        title: l10n.cashierTradeInLine(trade.variant.title),
        subtitle: details,
        trailing: Text(
          (-trade.valuation).format(),
          style: OrdoTypography.head.copyWith(color: OrdoColors.success),
        ),
      ),
    );
  }
}

/// Суммы смешанной оплаты: все способы, кроме последнего, вводятся
/// вручную, последний получает остаток.
class _Splits extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final payments = state.payments;
    return OrdoCard(
      child: Column(
        children: [
          for (final (i, method) in state.methods.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xxs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      paymentLabel(l10n, method),
                      style: OrdoTypography.body,
                    ),
                  ),
                  if (i == state.methods.length - 1)
                    Text(
                      payments[method]!.format(),
                      style: OrdoTypography.amountSmall.copyWith(
                        color: payments[method]!.isNegative
                            ? OrdoColors.danger
                            : null,
                      ),
                    )
                  else
                    SizedBox(
                      width: 140,
                      child: _AmountField(
                        key: ValueKey(method),
                        initial: state.amounts[method],
                        onChanged: (value) => ref
                            .read(cashierViewModelProvider.notifier)
                            .setAmount(
                              method,
                              value ?? const Money.zero(Currency.kgs),
                            ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AmountField extends StatefulWidget {
  const new({required this.initial, required this.onChanged, super.key});

  final Money? initial;
  final ValueChanged<Money?> onChanged;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  late final _controller = TextEditingController(
    text: switch (widget.initial) {
      final m? when !m.isZero => '${m.amountMinor ~/ 100}',
      _ => '',
    },
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    keyboardType: TextInputType.number,
    textAlign: TextAlign.right,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    style: OrdoTypography.amountSmall,
    decoration: const InputDecoration(
      isDense: true,
      suffixText: 'сом',
      border: OutlineInputBorder(borderRadius: OrdoRadii.mdAll),
    ),
    onChanged: (value) => widget.onChanged(parseSom(value)),
  );
}

/// Покупатель и условия долга или рассрочки.
class _DebtCard extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final terms = state.debtTerms ?? const DebtTerms(installment: false);
    final customer = state.customer;
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(
              customer?.name ?? l10n.cashierPickCustomer,
              style: OrdoTypography.label,
            ),
            subtitle: customer?.phone == null
                ? null
                : Text(customer!.phone!, style: OrdoTypography.caption),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final picked = await showCustomerSheet(context, customer);
              if (picked != null) vm.setCustomer(picked);
            },
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoSegmentedControl<bool>(
            segments: [
              OrdoSegment(value: false, label: l10n.cashierDebt),
              OrdoSegment(value: true, label: l10n.cashierInstallment),
            ],
            selected: terms.installment,
            onChanged: (installment) => vm.setDebtTerms(
              DebtTerms(installment: installment, months: installment ? 3 : 1),
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          if (terms.installment)
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final months in const [2, 3, 6, 9, 12])
                  OrdoChip(
                    label: l10n.cashierMonths(months),
                    selected: terms.months == months,
                    onSelected: (_) => vm.setDebtTerms(
                      DebtTerms(installment: true, months: months),
                    ),
                  ),
              ],
            )
          else
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final days in const [7, 14, 30])
                  OrdoChip(
                    label: l10n.cashierDays(days),
                    selected:
                        terms.dueDate != null &&
                        _daysFromNow(terms.dueDate!) == days,
                    onSelected: (_) => vm.setDebtTerms(
                      DebtTerms(
                        installment: false,
                        dueDate: DateTime.now().add(Duration(days: days)),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static int _daysFromNow(DateTime date) =>
      (date.difference(DateTime.now()).inHours / 24).round();
}
