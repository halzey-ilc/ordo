import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_done_screen.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Касса: чек, trade-in, способы оплаты, проведение.
class CashierScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(cashierViewModelProvider);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final location = ref.watch(currentLocationProvider);

    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        titleSpacing: OrdoSpacing.screen,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.cashierTitle, style: OrdoTypography.title),
            if (location != null)
              Text(
                location.name,
                style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.salesHistory,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SalesHistoryScreen(),
              ),
            ),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          if (state.held.isNotEmpty)
            IconButton(
              tooltip: l10n.cashierHeld,
              onPressed: () => _showHeld(context, ref),
              icon: Badge.count(
                count: state.held.length,
                child: const Icon(Icons.pending_actions_outlined),
              ),
            ),
          TextButton(
            onPressed: state.lines.isEmpty ? null : vm.hold,
            child: Text(l10n.cashierHold),
          ),
          const SizedBox(width: OrdoSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          OrdoSpacing.xs,
          OrdoSpacing.screen,
          OrdoSpacing.xl,
        ),
        children: [
          if (state.exchange case final exchange?)
            Padding(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
              child: OrdoCard(
                child: Row(
                  children: [
                    const Icon(Icons.swap_horiz, color: OrdoColors.info),
                    const SizedBox(width: OrdoSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.exchangeBanner(
                              exchange.credit.format(),
                              exchange.count,
                            ),
                            style: OrdoTypography.label,
                          ),
                          Text(
                            state.change.isPositive
                                ? l10n.exchangeChange(state.change.format())
                                : l10n.exchangeHint,
                            style: OrdoTypography.caption.copyWith(
                              color: state.change.isPositive
                                  ? OrdoColors.warning
                                  : OrdoColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: vm.cancelExchange,
                      child: Text(l10n.commonCancel),
                    ),
                  ],
                ),
              ),
            ),
          if (ref.watch(currentShiftProvider) case AsyncData(value: null))
            Padding(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
              child: OrdoCard(
                child: Row(
                  children: [
                    const Icon(Icons.lock_clock_outlined),
                    const SizedBox(width: OrdoSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.shiftClosedCashier,
                        style: OrdoTypography.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () => openShiftFlow(context, ref),
                      child: Text(l10n.shiftOpen),
                    ),
                  ],
                ),
              ),
            ),
          _SearchBar(
            onSearch: () => _search(context, ref),
            onScan: () => _scan(context, ref),
          ),
          const SizedBox(height: OrdoSpacing.md),
          if (state.lines.isEmpty && state.tradeIn == null)
            _EmptyCart(text: l10n.cashierEmpty)
          else
            OrdoCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, line) in state.lines.indexed)
                    _LineTile(
                      line: line,
                      onTap: () => _editLine(context, ref, i),
                      onRemove: () => vm.removeLine(i),
                    ),
                  if (state.tradeIn case final trade?)
                    _TradeInTile(trade: trade, onRemove: vm.clearTradeIn),
                ],
              ),
            ),
          const SizedBox(height: OrdoSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _tradeIn(context, ref),
              icon: const Icon(Icons.swap_horiz),
              label: Text(
                state.tradeIn == null
                    ? l10n.cashierAddTradeIn
                    : l10n.cashierEditTradeIn,
              ),
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          Text(l10n.cashierPayment, style: OrdoTypography.subtitle),
          const SizedBox(height: OrdoSpacing.sm),
          Wrap(
            spacing: OrdoSpacing.xs,
            runSpacing: OrdoSpacing.xs,
            children: [
              for (final method in PaymentMethod.values)
                OrdoChip(
                  label: paymentLabel(l10n, method),
                  selected: state.methods.contains(method),
                  onSelected: (_) => vm.toggleMethod(method),
                ),
            ],
          ),
          if (state.methods.length > 1) ...[
            const SizedBox(height: OrdoSpacing.sm),
            _Splits(state: state),
          ],
          if (state.hasDebt) ...[
            const SizedBox(height: OrdoSpacing.md),
            _DebtCard(state: state),
          ],
        ],
      ),
      bottomNavigationBar: _Footer(
        state: state,
        onComplete: () => _complete(context, ref),
      ),
    );
  }

  Future<void> _search(BuildContext context, WidgetRef ref) async {
    final variant = await showVariantPicker(context);
    if (variant == null || !context.mounted) return;
    await _addVariant(context, ref, variant);
  }

  Future<void> _addVariant(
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

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    await showScannerSheet(
      context,
      onCode: (code) async {
        final (result, variant) = await ref
            .read(cashierViewModelProvider.notifier)
            .onCode(code);
        if (!context.mounted) return false;
        switch (result) {
          case CashierScan.added:
            await scanFeedback(ok: true);
            return true;
          case CashierScan.pickUnit:
            Navigator.of(context).pop();
            await _addVariant(context, ref, variant!);
            return false;
          case CashierScan.notFound:
            _toast(context, l10n.cashierNotFound);
          case CashierScan.notOnHand:
            _toast(context, l10n.cashierNotOnHand);
          case CashierScan.alreadyInCart:
            _toast(context, l10n.cashierAlreadyInCart);
        }
        await scanFeedback(ok: false);
        return false;
      },
    );
  }

  Future<void> _editLine(BuildContext context, WidgetRef ref, int index) =>
      showLineEditor(context, index);

  Future<void> _tradeIn(BuildContext context, WidgetRef ref) async {
    final trade = await showTradeInSheet(
      context,
      ref.read(cashierViewModelProvider).tradeIn,
    );
    if (trade != null) {
      ref.read(cashierViewModelProvider.notifier).setTradeIn(trade);
    }
  }

  Future<void> _showHeld(BuildContext context, WidgetRef ref) async {
    final index = await showHeldCarts(context);
    if (index != null) {
      ref.read(cashierViewModelProvider.notifier).resume(index);
    }
  }

  Future<void> _complete(BuildContext context, WidgetRef ref) async {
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

class _SearchBar extends StatelessWidget {
  const new({required this.onSearch, required this.onScan});

  final VoidCallback onSearch;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Pressable(
            onPressed: onSearch,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
              decoration: const BoxDecoration(
                color: OrdoColors.surface,
                borderRadius: OrdoRadii.lgAll,
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: OrdoColors.muted),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.cashierSearch,
                      overflow: TextOverflow.ellipsis,
                      style: OrdoTypography.body.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: OrdoSpacing.sm),
        Pressable(
          onPressed: onScan,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: OrdoColors.graphite,
              borderRadius: OrdoRadii.lgAll,
            ),
            child: Semantics(
              label: l10n.cashierScan,
              child: const Icon(
                Icons.qr_code_scanner,
                color: OrdoColors.onGraphite,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(OrdoSpacing.xl),
    decoration: const BoxDecoration(
      color: OrdoColors.surfaceSunken,
      borderRadius: OrdoRadii.lgAll,
    ),
    child: Column(
      children: [
        const Icon(
          Icons.shopping_bag_outlined,
          size: 32,
          color: OrdoColors.muted,
        ),
        const SizedBox(height: OrdoSpacing.sm),
        Text(
          text,
          textAlign: TextAlign.center,
          style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
        ),
      ],
    ),
  );
}

class _LineTile extends StatelessWidget {
  const new({required this.line, required this.onTap, required this.onRemove});

  final CartLine line;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imei = switch (line.imei) {
      final v? => Imei.parse(v).valueOrNull?.display ?? v,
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
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.md,
          vertical: OrdoSpacing.xxs,
        ),
        leading: _ItemIcon(
          icon: line.unitId == null
              ? Icons.inventory_2_outlined
              : Icons.smartphone,
        ),
        title: Text(line.variant.title, style: OrdoTypography.label),
        subtitle: Text(
          imei == null ? l10n.cashierQty(line.qty) : l10n.cashierImei(imei),
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(line.total.format(), style: OrdoTypography.amountSmall),
            if (line.discount != null)
              Text(
                line.gross.format(),
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.muted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            if (line.belowMin)
              Text(
                l10n.cashierBelowMin,
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.danger,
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
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.md,
        vertical: OrdoSpacing.xxs,
      ),
      leading: const _ItemIcon(icon: Icons.swap_horiz, accent: true),
      title: Text(
        l10n.cashierTradeInLine(trade.variant.title),
        style: OrdoTypography.label,
      ),
      subtitle: Text(
        details,
        style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            (-trade.valuation).format(),
            style: OrdoTypography.amountSmall.copyWith(
              color: OrdoColors.success,
            ),
          ),
          IconButton(
            tooltip: l10n.cashierRemove,
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}

class _ItemIcon extends StatelessWidget {
  const new({required this.icon, this.accent = false});

  final IconData icon;
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: accent ? OrdoColors.lime : OrdoColors.surfaceSunken,
      borderRadius: OrdoRadii.mdAll,
    ),
    child: Icon(icon, size: 20, color: OrdoColors.graphite),
  );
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

class _Footer extends StatelessWidget {
  const new({required this.state, required this.onComplete});

  final CashierState state;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trade = state.tradeIn?.valuation;
    return Container(
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
      ),
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.screen,
        OrdoSpacing.md,
        OrdoSpacing.screen,
        OrdoSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      l10n.cashierGoods(state.gross.format()),
                      if (trade != null)
                        l10n.cashierTradeInSum((-trade).format()),
                    ].join(' · '),
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
                // Нажатие — скидка процентом на весь чек.
                InkWell(
                  borderRadius: OrdoRadii.smAll,
                  onTap: state.lines.isEmpty
                      ? null
                      : () => showCartDiscountSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.all(OrdoSpacing.xs),
                    child: Text(
                      l10n.cashierDiscount(state.discount.format()),
                      // Пустая корзина — скидку давать не на что, не ссылка.
                      style: state.lines.isEmpty
                          ? OrdoTypography.caption.copyWith(
                              color: OrdoColors.muted,
                            )
                          : OrdoTypography.caption.copyWith(
                              color: OrdoColors.info,
                              decoration: TextDecoration.underline,
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text(l10n.cashierToPay, style: OrdoTypography.body),
                ),
                Text(state.toPay.format(), style: OrdoTypography.headline),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton(
              label: l10n.cashierComplete,
              onPressed: state.lines.isEmpty || state.isPosting
                  ? null
                  : onComplete,
            ),
          ],
        ),
      ),
    );
  }
}
