import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

IconData expenseIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.rent => OrdoIcons.storefrontOutlined,
  ExpenseCategory.salary => OrdoIcons.groupOutlined,
  ExpenseCategory.taxi => OrdoIcons.localShippingOutlined,
  ExpenseCategory.utilities => OrdoIcons.homeOutlined,
  ExpenseCategory.supplies => OrdoIcons.shoppingBasketOutlined,
  ExpenseCategory.other => OrdoIcons.moreHoriz,
};

/// Расходы за 30 дней: сколько, на что и когда.
class ExpensesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final expenses = ref.watch(recentExpensesProvider).value ?? const [];
    final total = Money.sum(expenses.map((e) => e.amount), Currency.kgs);
    final byKind = <ExpenseCategory, Money>{};
    for (final e in expenses) {
      byKind[e.category] =
          (byKind[e.category] ?? const Money.zero(Currency.kgs)) + e.amount;
    }
    final kinds = byKind.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.expensesTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          child: OrdoButton(
            label: l10n.expenseAdd,
            icon: OrdoIcons.add,
            onPressed: () => addExpenseFlow(context, ref),
          ),
        ),
      ),
      body: expenses.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: OrdoEmptyState(
                  icon: OrdoIcons.paymentsOutlined,
                  title: l10n.expensesEmpty,
                  message: l10n.expensesEmptyHint,
                ),
              ),
            )
          : OrdoLazyList(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
              header: [
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.screen,
                  ),
                  padding: const EdgeInsets.all(OrdoSpacing.xlg),
                  decoration: const BoxDecoration(
                    color: OrdoColors.surface,
                    borderRadius: OrdoRadii.xlAll,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.expensesMonth,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                      OrdoAmount(
                        total,
                        countFromZero: false,
                        mutedCurrency: true,
                        size: OrdoAmountSize.medium,
                      ),
                      const SizedBox(height: OrdoSpacing.md),
                      for (final kind in kinds)
                        _KindBar(
                          category: kind.key,
                          amount: kind.value,
                          share: kind.value.amountMinor / total.amountMinor,
                        ),
                    ],
                  ),
                ),
                OrdoSectionHeader(l10n.moneyFlowAll),
              ],
              itemCount: expenses.length,
              itemBuilder: (_, i) {
                final e = expenses[i];
                return OrdoGroupItem(
                  index: i,
                  count: expenses.length,
                  child: OrdoRow(
                    leading: OrdoIconTile(
                      expenseIcon(e.category),
                      color: OrdoColors.offline,
                    ),
                    title: expenseLabel(l10n, e.category),
                    subtitle: [
                      debtDay(e.spentAt.toLocal()),
                      ?e.note,
                    ].join(' · '),
                    trailing: OrdoPrice(e.amount, style: OrdoTypography.head),
                  ),
                );
              },
            ),
    );
  }
}

/// Вид расхода: название, сумма и полоса доли.
class _KindBar extends StatelessWidget {
  const new({
    required this.category,
    required this.amount,
    required this.share,
  });

  final ExpenseCategory category;
  final Money amount;
  final double share;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs + 2),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                expenseLabel(AppLocalizations.of(context), category),
                style: OrdoTypography.subhead,
              ),
            ),
            OrdoPrice(amount, style: OrdoTypography.label),
          ],
        ),
        const SizedBox(height: OrdoSpacing.xs),
        ClipRRect(
          borderRadius: OrdoRadii.pillAll,
          child: LinearProgressIndicator(
            value: share,
            minHeight: 6,
            backgroundColor: OrdoColors.surfaceSunken,
            color: OrdoColors.primary,
          ),
        ),
      ],
    ),
  );
}
