import 'dart:async';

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
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/close_shift_screen.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

part 'shift_widgets_history.dart';
part 'shift_widgets_expense.dart';

/// Название способа оплаты по коду из базы.
String shiftMethodLabel(AppLocalizations l10n, String code) => switch (code) {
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
  final picked = await showOrdoSheet<(ExpenseCategory, Money, String)>(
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

/// Карточка смены на главной и в кассе.
class ShiftCard extends ConsumerWidget {
  const new({required this.onHistory, super.key});

  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shift = ref.watch(currentShiftProvider).value;
    if (shift == null) {
      return OrdoGroup(
        margin: EdgeInsets.zero,
        children: [
          OrdoRow(
            leading: const OrdoIconTile(
              OrdoIcons.lockClockOutlined,
              color: OrdoColors.offline,
            ),
            title: l10n.shiftClosed,
            emphasized: true,
            below: Wrap(
              spacing: OrdoSpacing.sm,
              runSpacing: OrdoSpacing.sm,
              children: [
                OrdoButton.small(
                  label: l10n.shiftOpen,
                  variant: OrdoButtonVariant.primary,
                  onPressed: () => openShiftFlow(context, ref),
                ),
                OrdoButton.small(
                  label: l10n.salesHistory,
                  onPressed: onHistory,
                ),
              ],
            ),
          ),
        ],
      );
    }
    final summary = ref.watch(shiftSummaryProvider(shift)).value;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(shift.openedAt.toLocal()));
    return OrdoGroup(
      margin: EdgeInsets.zero,
      children: [
        OrdoRow(
          leading: const OrdoIconTile(
            OrdoIcons.person,
            color: OrdoColors.success,
          ),
          title: l10n.shiftOpenSince(time),
          emphasized: true,
          subtitle: '${l10n.homeChecks} ${summary?.checks ?? 0}',
        ),
        OrdoRow(
          title: l10n.shiftCashInTill,
          trailing: Text(
            summary?.expectedCash.format() ?? '—',
            style: OrdoTypography.head,
          ),
        ),
        if (summary != null)
          for (final MapEntry(:key, :value) in summary.byMethod.entries)
            OrdoRow(
              title: shiftMethodLabel(l10n, key),
              trailing: Text(
                value.format(),
                style: OrdoTypography.callout.copyWith(color: OrdoColors.muted),
              ),
            ),
        Padding(
          padding: const EdgeInsets.all(OrdoSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: OrdoSpacing.sm,
            children: [
              OrdoButton(
                label: l10n.shiftClose,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CloseShiftScreen(shift: shift),
                  ),
                ),
              ),
              Row(
                spacing: OrdoSpacing.sm,
                children: [
                  for (final (label, onTap) in [
                    (l10n.expenseAdd, () => addExpenseFlow(context, ref)),
                    (l10n.salesHistory, onHistory),
                  ])
                    Expanded(
                      child: OrdoButton(
                        label: label,
                        variant: OrdoButtonVariant.tonal,
                        onPressed: onTap,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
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
