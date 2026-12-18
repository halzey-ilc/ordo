part of 'shift_widgets.dart';

// История чеков смены и карточка одного чека.

/// Чеки за сегодня и вчера: открыть, вернуть.
class SalesHistoryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sales = ref.watch(salesHistoryProvider(7)).value ?? const [];
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.salesHistory, style: OrdoTypography.title),
      ),
      body: sales.isEmpty
          ? Center(
              child: OrdoEmptyState(
                icon: OrdoIcons.receiptLongOutlined,
                title: l10n.salesHistoryEmpty,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              itemCount: sales.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: OrdoSpacing.sm),
              itemBuilder: (context, i) {
                final sale = sales[i];
                final at = sale.completedAt.toLocal();
                return OrdoCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SaleDetailsScreen(saleId: sale.id),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sale.lines.map((l) => l.title).join(', '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OrdoTypography.label,
                            ),
                            Text(
                              [
                                dates.formatShortMonthDay(at),
                                dates.formatTimeOfDay(
                                  TimeOfDay.fromDateTime(at),
                                ),
                                ?sale.customerName,
                                if (sale.refunded.isPositive)
                                  l10n.saleRefunded(sale.refunded.format()),
                              ].join(' · '),
                              style: OrdoTypography.caption.copyWith(
                                color: sale.refunded.isPositive
                                    ? OrdoColors.danger
                                    : OrdoColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        sale.total.format(),
                        style: OrdoTypography.amountSmall,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// Чек: строки, оплаты, возврат.
class SaleDetailsScreen extends ConsumerStatefulWidget {
  const new({required this.saleId, super.key});

  final String saleId;

  @override
  ConsumerState<SaleDetailsScreen> createState() => _SaleDetailsScreenState();
}

class _SaleDetailsScreenState extends ConsumerState<SaleDetailsScreen> {
  final Map<String, int> _refund = {};
  PaymentMethod _method = PaymentMethod.cash;
  bool _busy = false;

  Future<void> _doRefund(SaleRecord sale) async {
    final l10n = AppLocalizations.of(context);
    final sum = Money.sum([
      for (final l in sale.lines)
        if ((_refund[l.id] ?? 0) > 0) l.refundFor(_refund[l.id]!),
    ], Currency.kgs);
    // Чек в долг: сначала гасится долг, на руки — только остаток.
    final split = sale.refundSplit(sum);
    final method = paymentLabel(l10n, _method);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.refundConfirmTitle(sum.format())),
        content: Text(
          split.debt.isPositive
              ? l10n.refundDebtBody(
                  split.debt.format(),
                  split.payout.format(),
                  method,
                )
              : l10n.refundConfirmBody(method),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.refundAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(shiftRepositoryProvider)
        .refund(sale, _refund, _method);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        _toast(context, l10n.refundDone(value.format()));
        setState(_refund.clear);
      case Err(:final failure):
        _toast(context, shiftFailureText(l10n, failure));
    }
  }

  /// Обмен: выбранные строки идут в зачёт, касса открывается для
  /// нового товара. Проводится всё вместе, когда новый чек оплачен.
  Future<void> _startExchange(SaleRecord sale) async {
    final l10n = AppLocalizations.of(context);
    // В кассе уже идёт другой обмен: молча заменить — потерять его чек.
    final current = ref.read(cashierViewModelProvider).exchange;
    if (current != null && current.sale.id != sale.id) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.exchangeReplaceTitle),
          content: Text(l10n.exchangeReplaceBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.exchangeReplace),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    ref
        .read(cashierViewModelProvider.notifier)
        .startExchange(ExchangeReturn(sale: sale, lines: Map.of(_refund)));
    final router = GoRouter.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    router.go(AppRoutes.dashboard);
    unawaited(router.push(AppRoutes.cashier));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sale = ref.watch(saleRecordProvider(widget.saleId)).value;
    if (sale == null) {
      return const Scaffold(backgroundColor: OrdoColors.background);
    }
    final selected = _refund.values.any((q) => q > 0);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(sale.total.format(), style: OrdoTypography.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          OrdoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final line in sale.lines)
                  ListTile(
                    title: Text(line.title, style: OrdoTypography.label),
                    subtitle: Text(
                      [
                        if (line.imei case final imei?)
                          'IMEI $imei'
                        else
                          l10n.cashierQty(line.qty),
                        if (line.refundedQty > 0)
                          l10n.refundReturned(line.refundedQty),
                      ].join(' · '),
                    ),
                    trailing: line.refundableQty == 0
                        ? Text(line.total.format())
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (line.refundableQty > 1)
                                IconButton(
                                  tooltip: l10n.cashierLess,
                                  onPressed: (_refund[line.id] ?? 0) > 0
                                      ? () => setState(
                                          () => _refund[line.id] =
                                              _refund[line.id]! - 1,
                                        )
                                      : null,
                                  icon: const Icon(OrdoIcons.remove),
                                ),
                              Checkbox(
                                value: (_refund[line.id] ?? 0) > 0,
                                onChanged: (v) => setState(
                                  () => _refund[line.id] = v ?? false
                                      ? line.refundableQty
                                      : 0,
                                ),
                              ),
                              if (line.refundableQty > 1)
                                Text('${_refund[line.id] ?? 0}'),
                            ],
                          ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          for (final MapEntry(:key, :value) in sale.payments.entries)
            _Line(shiftMethodLabel(l10n, key), value.format()),
          if (sale.refunded.isPositive)
            _Line(
              l10n.refundTotal,
              sale.refunded.format(),
              color: OrdoColors.danger,
            ),
          if (selected) ...[
            const SizedBox(height: OrdoSpacing.md),
            Text(l10n.refundHow, style: OrdoTypography.subtitle),
            const SizedBox(height: OrdoSpacing.xs),
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final m in PaymentMethod.values)
                  if (m != PaymentMethod.debt)
                    OrdoChip(
                      label: paymentLabel(l10n, m),
                      selected: _method == m,
                      onSelected: (_) => setState(() => _method = m),
                    ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: sale.fullyRefunded
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.screen),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OrdoButton(
                      label: selected ? l10n.refundAction : l10n.refundPick,
                      onPressed: !selected || _busy
                          ? null
                          : () => _doRefund(sale),
                    ),
                    if (selected) ...[
                      const SizedBox(height: OrdoSpacing.sm),
                      OrdoButton.secondary(
                        label: l10n.exchangeAction,
                        onPressed: _busy ? null : () => _startExchange(sale),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
