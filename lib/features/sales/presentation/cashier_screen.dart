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
import 'package:ordo/features/sales/presentation/sale_scan_screen.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Касса: чек сверху, оплата внизу. Продажа проводится сразу, без «Вы
/// уверены?»: на экране «Продано» есть 5 секунд, чтобы её вернуть.
class CashierScreen extends ConsumerStatefulWidget {
  const new({this.scan = false, this.onReceipt, super.key});

  /// Открыть сразу со сканером: главная кнопка продажи. С начатым чеком
  /// сканер сам не открывается.
  final bool scan;

  /// «Приход» на экране сканера.
  /// Уйти в приход; с фото накладной, если оно уже прочитано.
  final ValueChanged<PhotoCodes?>? onReceipt;

  @override
  ConsumerState<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends ConsumerState<CashierScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.scan && ref.read(cashierViewModelProvider).lines.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_scan(first: true)),
      );
    }
  }

  /// [first] — касса открылась сканером: закрыли его без товара, значит,
  /// продажи не будет.
  Future<void> _scan({bool first = false}) async {
    final result = await Navigator.of(context).push<ScanResult>(
      PageRouteBuilder(
        transitionDuration: first ? Duration.zero : OrdoMotion.base,
        pageBuilder: (_, _, _) =>
            SaleScanScreen(showReceipt: widget.onReceipt != null),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    if (!mounted) return;
    final exit = result?.exit;
    if (exit == ScanExit.receipt) {
      widget.onReceipt?.call(result?.photo);
    } else if (first &&
        exit != ScanExit.cart &&
        ref.read(cashierViewModelProvider).lines.isEmpty) {
      await Navigator.of(context).maybePop();
    }
  }

  Future<void> _search() async {
    final variant = await showVariantPicker(context);
    if (variant == null || !mounted) return;
    await addToCart(context, ref, variant);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(cashierViewModelProvider);
    final pilot = ref.watch(cashierPilotProvider);
    return CashierPilotFrame(
      child: Scaffold(
        backgroundColor: OrdoColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(state: state),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrdoSpacing.lg,
                  OrdoSpacing.xs,
                  OrdoSpacing.lg,
                  OrdoSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SearchPill(onTap: _search, query: pilot?.query),
                    ),
                    const SizedBox(width: OrdoSpacing.sm),
                    Pressable(
                      onPressed: _scan,
                      semanticLabel: l10n.cashierScan,
                      child: Container(
                        width: OrdoSizes.controlSmall,
                        height: OrdoSizes.controlSmall,
                        decoration: const BoxDecoration(
                          gradient: OrdoGradients.primary,
                          borderRadius: OrdoRadii.smAll,
                        ),
                        child: const Icon(
                          OrdoIcons.qrCodeScanner,
                          color: OrdoColors.onGraphite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _Cart(state: state)),
              CashierCheckout(state: state),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Назад», название со сменой, отложенные и история чеков.
class _Header extends ConsumerWidget {
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shift = switch (ref.watch(currentShiftProvider)) {
      AsyncData(value: final s?) => l10n.shiftOpenSince(
        MaterialLocalizations.of(context)
            .formatTimeOfDay(TimeOfDay.fromDateTime(s.openedAt.toLocal())),
      ),
      AsyncData(value: null) => l10n.shiftClosed,
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.md,
        OrdoSpacing.xs,
        OrdoSpacing.md,
        0,
      ),
      child: SizedBox(
        height: OrdoSizes.control,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.cashierTitle, style: OrdoTypography.head),
                ),
                if (shift != null)
                  Text(
                    shift,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(right: OrdoSpacing.sm),
                  textStyle: OrdoTypography.callout,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(OrdoIcons.chevronLeft),
                label: Text(l10n.chatBack, semanticsLabel: l10n.cashierClose),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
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
                        if (index != null) {
                          ref
                              .read(cashierViewModelProvider.notifier)
                              .resume(index);
                        }
                      },
                    ),
                  // С товаром в чеке нужнее «Отложить», с пустым — история.
                  if (state.lines.isNotEmpty && state.exchange == null)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(left: OrdoSpacing.sm),
                        textStyle: OrdoTypography.callout,
                      ),
                      onPressed: ref
                          .read(cashierViewModelProvider.notifier)
                          .hold,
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
            ),
          ],
        ),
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
  const new({required this.state});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final count = state.lines.fold(0, (n, l) => n + l.qty);
    final filled = state.lines.isNotEmpty || state.tradeIn != null;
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
        if (!filled)
          OrdoEmptyState(
            icon: OrdoIcons.qrCodeScanner,
            title: l10n.cashierEmpty,
          )
        else ...[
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
        if (state.tradeIn == null)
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
