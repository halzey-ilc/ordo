import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/router.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/sales/presentation/cashier_screen.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String _methodLabel(AppLocalizations l10n, String code) => switch (code) {
  'cash' => l10n.payCash,
  'mbank' => l10n.payMbank,
  'odengi' => l10n.payOdengi,
  'card' => l10n.payCard,
  'debt' => l10n.payDebt,
  'trade_in' => l10n.homeTradeIn,
  _ => code,
};

String shiftFailureText(AppLocalizations l10n, ShiftFailure failure) =>
    switch (failure) {
      ShiftNoLocation() => l10n.saleErrorNoLocation,
      ShiftAlreadyOpen() => l10n.shiftAlreadyOpen,
      RefundEmpty() => l10n.refundEmpty,
      RefundTooMany() => l10n.refundTooMany,
      ExpenseInvalid() => l10n.expenseInvalid,
    };

void _toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Ввод суммы в сомах в диалоге. `null` — отмена.
Future<Money?> _askAmount(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String? hint,
}) async {
  final controller = TextEditingController();
  final value = await showDialog<Money>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint != null) ...[
            Text(hint, style: OrdoTypography.bodySmall),
            const SizedBox(height: OrdoSpacing.sm),
          ],
          OrdoTextField(
            label: label,
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(
            controller.text.trim().isEmpty
                ? const Money.zero(Currency.kgs)
                : parseSom(controller.text),
          ),
          child: Text(action),
        ),
      ],
    ),
  );
  controller.dispose();
  return value;
}

/// Открыть смену: размен в кассе на начало.
Future<void> openShiftFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final location = ref.read(currentLocationProvider);
  if (location == null) return;
  final cash = await _askAmount(
    context,
    title: l10n.shiftOpenTitle,
    label: l10n.shiftOpeningCash,
    action: l10n.shiftOpen,
  );
  if (cash == null || !context.mounted) return;
  final result = await ref
      .read(shiftRepositoryProvider)
      .openShift(location, cash);
  if (!context.mounted) return;
  if (result case Err(:final failure)) {
    _toast(context, shiftFailureText(l10n, failure));
  }
}

/// Записать расход из кассы.
Future<void> addExpenseFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final location = ref.read(currentLocationProvider);
  if (location == null) return;
  final picked = await showModalBottomSheet<(ExpenseCategory, Money, String)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: OrdoColors.background,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: const _ExpenseSheet(),
    ),
  );
  if (picked == null || !context.mounted) return;
  final (category, amount, note) = picked;
  final result = await ref
      .read(shiftRepositoryProvider)
      .addExpense(location, category, amount, note: note);
  if (!context.mounted) return;
  _toast(context, switch (result) {
    Ok() => l10n.expenseSaved,
    Err(:final failure) => shiftFailureText(l10n, failure),
  });
}

String expenseLabel(AppLocalizations l10n, ExpenseCategory c) => switch (c) {
  ExpenseCategory.rent => l10n.expenseRent,
  ExpenseCategory.salary => l10n.expenseSalary,
  ExpenseCategory.taxi => l10n.expenseTaxi,
  ExpenseCategory.utilities => l10n.expenseUtilities,
  ExpenseCategory.supplies => l10n.expenseSupplies,
  ExpenseCategory.other => l10n.expenseOther,
};

class _ExpenseSheet extends StatefulWidget {
  const new();

  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  ExpenseCategory _category = ExpenseCategory.taxi;
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = parseSom(_amount.text);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.expenseTitle, style: OrdoTypography.title),
          const SizedBox(height: OrdoSpacing.md),
          Wrap(
            spacing: OrdoSpacing.xs,
            runSpacing: OrdoSpacing.xs,
            children: [
              for (final c in ExpenseCategory.values)
                OrdoChip(
                  label: expenseLabel(l10n, c),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoTextField(
            label: l10n.debtPayAmount,
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoTextField(label: l10n.expenseNote, controller: _note),
          const SizedBox(height: OrdoSpacing.sm),
          Text(
            l10n.expenseFromTill,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.commonSave,
            onPressed: amount == null || !amount.isPositive
                ? null
                : () =>
                      Navigator.of(context)
                          .pop((_category, amount, _note.text)),
          ),
        ],
      ),
    );
  }
}

/// Карточка смены на главной и в кассе.
class ShiftCard extends ConsumerWidget {
  const new({required this.onHistory, super.key});

  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shift = ref.watch(currentShiftProvider).value;
    if (shift == null) {
      // Кнопки — отдельной строкой: на узком экране они зажимали текст
      // до переноса по буквам.
      return OrdoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.lock_clock_outlined),
                const SizedBox(width: OrdoSpacing.sm),
                Expanded(
                  child: Text(l10n.shiftClosed, style: OrdoTypography.label),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                TextButton(
                  onPressed: onHistory,
                  child: Text(l10n.salesHistory),
                ),
                const Spacer(),
                OrdoButton(
                  label: l10n.shiftOpen,
                  expand: false,
                  onPressed: () => openShiftFlow(context, ref),
                ),
              ],
            ),
          ],
        ),
      );
    }
    final summary = ref.watch(shiftSummaryProvider(shift)).value;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(shift.openedAt.toLocal()));
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: OrdoColors.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: OrdoSpacing.xs),
              Expanded(
                child: Text(
                  l10n.shiftOpenSince(time),
                  style: OrdoTypography.subtitle,
                ),
              ),
              Text(
                l10n.homeChecks,
                style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
              ),
              const SizedBox(width: OrdoSpacing.xxs),
              Text('${summary?.checks ?? 0}', style: OrdoTypography.label),
            ],
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(l10n.shiftCashInTill, style: OrdoTypography.body),
              ),
              Text(
                summary?.expectedCash.format() ?? '—',
                style: OrdoTypography.amountSmall,
              ),
            ],
          ),
          if (summary != null)
            for (final MapEntry(:key, :value) in summary.byMethod.entries)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _methodLabel(l10n, key),
                      style: OrdoTypography.caption.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ),
                  Text(value.format(), style: OrdoTypography.caption),
                ],
              ),
          const SizedBox(height: OrdoSpacing.sm),
          Wrap(
            spacing: OrdoSpacing.xs,
            children: [
              TextButton.icon(
                onPressed: onHistory,
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: Text(l10n.salesHistory),
              ),
              TextButton.icon(
                onPressed: () => addExpenseFlow(context, ref),
                icon: const Icon(Icons.remove_circle_outline, size: 18),
                label: Text(l10n.expenseAdd),
              ),
              TextButton.icon(
                onPressed: () => _close(context, ref, shift, summary),
                icon: const Icon(Icons.lock_outline, size: 18),
                label: Text(l10n.shiftClose),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _close(
    BuildContext context,
    WidgetRef ref,
    Shift shift,
    ShiftSummary? summary,
  ) async {
    final l10n = AppLocalizations.of(context);
    final counted = await _askAmount(
      context,
      title: l10n.shiftCloseTitle,
      label: l10n.shiftCounted,
      action: l10n.shiftClose,
      hint: l10n.shiftCountHint,
    );
    if (counted == null || !context.mounted) return;
    final result = await ref
        .read(shiftRepositoryProvider)
        .closeShift(shift, counted);
    if (!context.mounted) return;
    switch (result) {
      case Ok(value: final expected):
        final diff = counted - expected;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(diff.isZero ? l10n.shiftBalanced : l10n.shiftMismatch),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Line(l10n.shiftExpected, expected.format()),
                _Line(l10n.shiftCounted, counted.format()),
                if (!diff.isZero)
                  _Line(
                    diff.isNegative ? l10n.shiftShort : l10n.shiftOver,
                    (diff.isNegative ? -diff : diff).format(),
                    color: OrdoColors.danger,
                  ),
                if (!diff.isZero) ...[
                  const SizedBox(height: OrdoSpacing.sm),
                  Text(l10n.shiftOwnerNotified, style: OrdoTypography.caption),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonClose),
              ),
            ],
          ),
        );
      case Err(:final failure):
        _toast(context, shiftFailureText(l10n, failure));
    }
  }
}

class _Line extends StatelessWidget {
  const new(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xxs),
    child: Row(
      children: [
        Expanded(child: Text(label, style: OrdoTypography.body)),
        Text(value, style: OrdoTypography.amountSmall.copyWith(color: color)),
      ],
    ),
  );
}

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
              child: Text(
                l10n.salesHistoryEmpty,
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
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
    router.go(AppRoutes.cashier);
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
                                  icon: const Icon(Icons.remove),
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
            _Line(_methodLabel(l10n, key), value.format()),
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

/// Расходы за месяц.
class ExpensesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final expenses = ref.watch(recentExpensesProvider).value ?? const [];
    final total = Money.sum(expenses.map((e) => e.amount), Currency.kgs);
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.expensesTitle, style: OrdoTypography.title),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: OrdoColors.lime,
        foregroundColor: OrdoColors.graphite,
        onPressed: () => addExpenseFlow(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.expenseAdd),
      ),
      body: OrdoLazyList(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        header: [
          _Line(l10n.expensesMonth, total.format()),
          const SizedBox(height: OrdoSpacing.sm),
        ],
        itemCount: expenses.length,
        itemBuilder: (_, i) {
          final e = expenses[i];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              expenseLabel(l10n, e.category),
              style: OrdoTypography.label,
            ),
            subtitle: Text(
              [
                dates.formatMediumDate(e.spentAt.toLocal()),
                ?e.note,
              ].join(' · '),
            ),
            trailing: Text(
              e.amount.format(),
              style: OrdoTypography.amountSmall,
            ),
          );
        },
      ),
    );
  }
}
