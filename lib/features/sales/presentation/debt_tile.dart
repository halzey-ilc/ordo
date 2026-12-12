import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/debt_book.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/debt_screen.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void openDebt(BuildContext context, DebtSummary debt) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => DebtScreen(debt: debt)));

/// Должник в списке: кто, за что, когда платёж и сколько осталось.
/// Действия — внутри карточки: список читается, а не нажимается.
class DebtTile extends StatelessWidget {
  const new({required this.debt, required this.today, super.key});

  final DebtSummary debt;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final late = debt.overdue(today);
    return _PersonRow(
      name: debt.customerName,
      subtitle: [
        ?debt.item,
        if (debt.installment) l10n.debtSteps(debt.paidSteps, debt.totalSteps),
      ].join(' · '),
      note: debtDueText(l10n, debt, today),
      amount: debt.rest,
      late: late,
      soon: debt.dueToday(today),
      bar: PaidBar(debt: debt, late: late),
      onTap: () => openDebt(context, debt),
    );
  }
}

/// Один ожидаемый платёж: календарь и «Ближайшие платежи».
class DuePaymentTile extends StatelessWidget {
  const new({required this.payment, required this.today, super.key});

  final DuePayment payment;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (:debt, :step) = payment;
    final days = DateUtils.dateOnly(step.due)
        .difference(DateUtils.dateOnly(today))
        .inDays;
    return _PersonRow(
      name: debt.customerName,
      subtitle: debt.item ?? '',
      note: switch (days) {
        < 0 => l10n.debtLate(-days),
        0 => l10n.debtDueToday,
        1 => l10n.debtDueTomorrow,
        _ => debtDay(step.due),
      },
      amount: step.left,
      late: days < 0,
      soon: days == 0,
      onTap: () => openDebt(context, debt),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const new({
    required this.name,
    required this.subtitle,
    required this.note,
    required this.amount,
    required this.late,
    required this.soon,
    required this.onTap,
    this.bar,
  });

  final String name;
  final String subtitle;

  /// Срок словами.
  final String note;
  final Money amount;
  final bool late;
  final bool soon;
  final Widget? bar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.md,
      ),
      child: Row(
        children: [
          OrdoAvatar(name, size: 44, colorful: true),
          const SizedBox(width: OrdoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrdoTypography.head,
                      ),
                    ),
                    const SizedBox(width: OrdoSpacing.sm),
                    OrdoPrice(
                      amount,
                      style: OrdoTypography.head.copyWith(
                        color: late ? OrdoColors.danger : null,
                      ),
                      unitColor: late ? OrdoColors.danger : OrdoColors.muted,
                    ),
                  ],
                ),
                const SizedBox(height: OrdoSpacing.xxs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: OrdoSpacing.sm),
                    Text(
                      note,
                      style: OrdoTypography.caption.copyWith(
                        color: late
                            ? OrdoColors.danger
                            : soon
                            ? OrdoColors.warning
                            : OrdoColors.muted,
                      ),
                    ),
                  ],
                ),
                if (bar != null) ...[
                  const SizedBox(height: OrdoSpacing.sm),
                  bar!,
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
