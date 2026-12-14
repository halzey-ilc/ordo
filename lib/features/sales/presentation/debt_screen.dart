import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/debt_actions.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/features/sales/presentation/money_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Карточка долга: сколько осталось, график по датам, история платежей.
class DebtScreen extends ConsumerStatefulWidget {
  const new({required this.debt, super.key});

  /// Как долг выглядел в списке: экран открывается без ожидания.
  final DebtSummary debt;

  @override
  ConsumerState<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends ConsumerState<DebtScreen> {
  late DebtSummary _debt = widget.debt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final open = ref.watch(openDebtsProvider).value;
    final fresh = open?.where((d) => d.id == widget.debt.id).firstOrNull;
    if (fresh != null) _debt = fresh;
    // Долг ушёл из открытых: последний платёж его закрыл.
    final closed = open != null && fresh == null;
    final debt = _debt;
    final today = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: Text(debt.installment ? l10n.debtInstallment : l10n.debtSimple),
      ),
      bottomNavigationBar: closed
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.screen),
                child: OrdoButton(
                  label: l10n.debtPayAccept,
                  onPressed: () => acceptDebtPayment(context, ref, debt),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        children: [
          _Hero(debt: debt, today: today, closed: closed),
          if (!closed) ...[
            const SizedBox(height: OrdoSpacing.md),
            OrdoQuickActions(
              children: [
                OrdoQuickAction(
                  icon: OrdoIcons.whatsapp,
                  brand: OrdoColors.whatsapp,
                  label: l10n.debtWrite,
                  onPressed: debt.customerPhone == null
                      ? null
                      : () => remindDebt(context, debt),
                ),
                OrdoQuickAction(
                  icon: OrdoIcons.callOutlined,
                  label: l10n.debtCall,
                  onPressed: debt.customerPhone == null
                      ? null
                      : () => callDebtor(context, debt),
                ),
              ],
            ),
          ],
          if (debt.steps.isNotEmpty) ...[
            OrdoSectionHeader(l10n.debtSchedule),
            OrdoGroup(
              children: [
                for (final (i, step) in debt.steps.indexed)
                  _StepRow(
                    number: i + 1,
                    step: step,
                    paid: closed || step.isPaid,
                    next: !closed && i == debt.paidSteps,
                    today: today,
                  ),
              ],
            ),
          ],
          OrdoSectionHeader(l10n.debtHistory),
          _History(debtId: debt.id),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const new({required this.debt, required this.today, required this.closed});

  final DebtSummary debt;
  final DateTime today;
  final bool closed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final late = !closed && debt.overdue(today);
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      padding: const EdgeInsets.all(OrdoSpacing.xlg),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OrdoAvatar(debt.customerName, size: 52, colorful: true),
              const SizedBox(width: OrdoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(debt.customerName, style: OrdoTypography.title2),
                    Text(
                      [
                        ?debt.item,
                        l10n.debtSince(debtDay(debt.createdAt.toLocal())),
                      ].join(' · '),
                      style: muted,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.xlg),
          if (closed) ...[
            Text(
              l10n.debtClosed,
              style: OrdoTypography.title1.copyWith(color: OrdoColors.success),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(l10n.debtClosedHint, style: muted),
          ] else ...[
            Row(
              children: [
                Expanded(child: Text(l10n.debtLeft, style: muted)),
                OrdoBadge(
                  debtDueText(l10n, debt, today),
                  tone: late
                      ? OrdoBadgeTone.danger
                      : debt.dueToday(today)
                      ? OrdoBadgeTone.warning
                      : OrdoBadgeTone.primary,
                ),
              ],
            ),
            OrdoAmount(
              debt.rest,
              countFromZero: false,
              mutedCurrency: true,
              style: OrdoTypography.display,
            ),
            const SizedBox(height: OrdoSpacing.md),
            PaidBar(debt: debt, late: late),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.debtPaidOf(debt.paid.format(), debt.principal.format()),
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}

/// Шаг графика: номер или галочка, дата, сумма и состояние словом.
class _StepRow extends StatelessWidget {
  const new({
    required this.number,
    required this.step,
    required this.paid,
    required this.next,
    required this.today,
  });

  final int number;
  final DebtStep step;
  final bool paid;
  final bool next;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final late =
        !paid &&
        DateUtils.dateOnly(step.due).isBefore(DateUtils.dateOnly(today));
    final color = paid
        ? OrdoColors.success
        : late
        ? OrdoColors.danger
        : next
        ? OrdoColors.primary
        : OrdoColors.muted;
    final note = [
      if (paid)
        l10n.debtStepPaid
      else if (late)
        l10n.debtStepLate
      else if (next)
        l10n.debtStepNext,
      if (!paid && step.paid.isPositive) l10n.debtStepPart(step.paid.format()),
    ].join(' · ');
    return OrdoRow(
      leading: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: paid
            ? Icon(OrdoIcons.check, size: 18, color: color)
            : Text(
                '$number',
                style: OrdoTypography.label.copyWith(color: color),
              ),
      ),
      title: debtDay(step.due),
      subtitle: note.isEmpty ? null : note,
      trailing: OrdoPrice(
        step.amount,
        style: OrdoTypography.head.copyWith(
          color: paid
              ? OrdoColors.muted
              : color == OrdoColors.danger
              ? OrdoColors.danger
              : null,
        ),
      ),
    );
  }
}

class _History extends ConsumerWidget {
  const new({required this.debtId});

  final String debtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final payments = ref.watch(debtPaymentsProvider(debtId)).value;
    if (payments == null) return const SizedBox.shrink();
    if (payments.isEmpty) {
      return OrdoGroup(
        children: [
          OrdoRow(
            leading: const OrdoIconTile(
              OrdoIcons.history,
              color: OrdoColors.offline,
            ),
            title: l10n.debtHistoryEmpty,
          ),
        ],
      );
    }
    final time = DateFormat('d MMMM, HH:mm', 'ru');
    return OrdoGroup(
      children: [
        for (final p in payments)
          OrdoRow(
            leading: AccountMark(p.method, size: 36),
            title: paymentLabel(l10n, p.method),
            subtitle: time.format(p.at.toLocal()),
            trailing: OrdoPrice(
              p.amount,
              style: OrdoTypography.head.copyWith(color: OrdoColors.success),
            ),
          ),
      ],
    );
  }
}
