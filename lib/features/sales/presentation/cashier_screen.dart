import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/cashier_cart.dart';
import 'package:ordo/features/sales/presentation/cashier_checkout.dart';
import 'package:ordo/features/sales/presentation/cashier_payment.dart';
import 'package:ordo/features/sales/presentation/cashier_pilot.dart';
import 'package:ordo/features/sales/presentation/cashier_pilot_frame.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Касса: камера сверху, чек под ней, оплата внизу. Отсканировал — товар
/// уже в чеке, отдельного экрана сканера нет. Продажа проводится сразу,
/// без «Вы уверены?»: на экране «Продано» есть 5 секунд, чтобы её вернуть.
class CashierScreen extends ConsumerStatefulWidget {
  const new({this.scan = false, this.onReceipt, super.key});

  /// Открыть с включённой камерой: главная кнопка продажи.
  final bool scan;

  /// Переключиться на приход.
  final VoidCallback? onReceipt;

  @override
  ConsumerState<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends ConsumerState<CashierScreen> {
  Future<void> _search() async {
    final variant = await showVariantPicker(context);
    if (variant == null || !mounted) return;
    await addToCart(context, ref, variant);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cashierViewModelProvider);
    final pilot = ref.watch(cashierPilotProvider);
    final filled = state.lines.isNotEmpty || state.tradeIn != null;
    return CashierPilotFrame(
      child: ScanDesk(
        side: DeskSide.sale,
        onSide: widget.onReceipt,
        onClose: () => Navigator.of(context).maybePop(),
        onRead: (read) => scanIntoCart(context, ref, read),
        startOpen: widget.scan && !filled,
        hits: state.lines.fold(0, (n, l) => n + l.qty),
        empty: !filled,
        trailing: _Actions(state: state),
        below: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.md,
            0,
            OrdoSpacing.md,
            OrdoSpacing.sm,
          ),
          child: _SearchPill(onTap: _search, query: pilot?.query),
        ),
        // Платить пока не за что: кнопки оплаты появятся с товаром.
        bottom: filled ? CashierCheckout(state: state) : null,
        child: _Cart(state: state, filled: filled),
      ),
    );
  }
}

/// Отложенные, «Отложить» и история чеков.
class _Actions extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.held.isNotEmpty)
            OrdoCircleButton(
              icon: OrdoIcons.pendingActionsOutlined,
              semanticLabel: l10n.cashierHeld,
              badge: OrdoCounter(state.held.length, accent: true),
              onPressed: () async {
                final index = await showHeldCarts(context);
                if (index != null) vm.resume(index);
              },
            ),
          // С товаром в чеке нужнее «Отложить», с пустым — история.
          if (state.lines.isNotEmpty && state.exchange == null)
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                textStyle: OrdoTypography.label,
              ),
              onPressed: vm.hold,
              child: Text(l10n.cashierHoldShort),
            )
          else
            OrdoCircleButton(
              icon: OrdoIcons.receiptLongOutlined,
              semanticLabel: l10n.salesHistory,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SalesHistoryScreen(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Поиск товара по названию, штрихкоду или IMEI.
class _SearchPill extends StatelessWidget {
  const new({required this.onTap, this.query});

  final VoidCallback onTap;

  /// Что ищет помощник, пока ведёт кассу.
  final String? query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      onPressed: onTap,
      semanticLabel: l10n.cashierSearch,
      child: Container(
        height: OrdoSizes.controlSmall,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
        decoration: const BoxDecoration(
          color: OrdoColors.surfaceSunken,
          borderRadius: OrdoRadii.smAll,
        ),
        child: Row(
          children: [
            const Icon(OrdoIcons.search, size: 18, color: OrdoColors.muted),
            const SizedBox(width: OrdoSpacing.sm),
            Expanded(
              child: Text(
                query ?? l10n.cashierSearch,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrdoTypography.callout.copyWith(color: OrdoColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Позиции чека, предупреждения, trade-in и условия долга.
class _Cart extends ConsumerWidget {
  const new({required this.state, required this.filled});

  final CashierState state;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final count = state.lines.fold(0, (n, l) => n + l.qty);
    return ListView(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.lg),
      children: [
        if (state.exchange case final exchange?)
          CashierBanner(
            icon: OrdoIcons.swapHoriz,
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
          CashierBanner(
            icon: OrdoIcons.lockClockOutlined,
            title: l10n.shiftClosedCashier,
            action: l10n.shiftOpen,
            onAction: () => openShiftFlow(context, ref),
          ),
        if (filled) ...[
          OrdoSectionHeader(l10n.cashierInCart(count)),
          OrdoGroup(
            children: [
              for (final (i, line) in state.lines.indexed)
                CashierLineTile(
                  line: line,
                  onTap: () => showLineEditor(context, i),
                  onRemove: () => vm.removeLine(i),
                  onQty: line.unitId == null ? (q) => vm.setQty(i, q) : null,
                ),
              if (state.tradeIn case final trade?)
                CashierTradeInTile(trade: trade, onRemove: vm.clearTradeIn),
            ],
          ),
        ],
        if (filled && state.tradeIn == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.lg,
              OrdoSpacing.sm,
              OrdoSpacing.lg,
              0,
            ),
            child: _TradeInButton(
              onTap: () async {
                final trade = await showTradeInSheet(context, null);
                if (trade != null) vm.setTradeIn(trade);
              },
            ),
          ),
        if (state.hasDebt)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.lg,
              OrdoSpacing.md,
              OrdoSpacing.lg,
              0,
            ),
            child: CashierDebtCard(state: state),
          ),
      ],
    );
  }
}

class _TradeInButton extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Container(
      height: OrdoSizes.minTouchTarget,
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(OrdoIcons.northEast, size: 18, color: OrdoColors.primary),
          const SizedBox(width: OrdoSpacing.sm),
          Text(
            AppLocalizations.of(context).cashierTakeTradeIn,
            style: OrdoTypography.callout.copyWith(color: OrdoColors.primary),
          ),
        ],
      ),
    ),
  );
}
