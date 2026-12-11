import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_screen.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debts_screen.g.dart';

@riverpod
Stream<List<DebtSummary>> openDebts(Ref ref) =>
    ref.watch(saleRepositoryProvider).watchDebts();

enum _DebtFilter { all, overdue, today }

/// «Деньги»: кто сколько должен, просрочки и платежи сегодня. Напоминание
/// уходит в WhatsApp одним касанием, отчёты — ссылкой справа сверху.
class DebtsScreen extends ConsumerStatefulWidget {
  const new({this.onReports, super.key});

  final VoidCallback? onReports;

  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  _DebtFilter _filter = _DebtFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final debts = ref.watch(openDebtsProvider).value ?? const [];
    final today = DateTime.now();
    final overdue = debts.where((d) => d.overdue(today)).toList();
    final dueToday = debts.where((d) => d.dueToday(today)).toList();
    final shown = switch (_filter) {
      _DebtFilter.all => debts,
      _DebtFilter.overdue => overdue,
      _DebtFilter.today => dueToday,
    };
    Money sum(Iterable<Money> items) => Money.sum(items, Currency.kgs);
    final clients = debts.map((d) => d.customerName).toSet().length;
    final onDark = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.tabBarClearance),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xlg,
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.moneyTitle,
                        style: OrdoTypography.largeTitle,
                      ),
                    ),
                  ),
                  if (widget.onReports case final open?)
                    TextButton.icon(
                      onPressed: open,
                      icon: const Icon(Icons.bar_chart),
                      label: Text(l10n.moneyReports),
                    ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              padding: const EdgeInsets.all(OrdoSpacing.xlg),
              decoration: const BoxDecoration(
                color: OrdoColors.primary,
                borderRadius: OrdoRadii.heroAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.moneyOwedToYou, style: onDark),
                  Text(
                    sum(debts.map((d) => d.rest)).format(),
                    style: OrdoTypography.display.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  Text(l10n.debtsClients(clients), style: onDark),
                  const SizedBox(height: OrdoSpacing.lg),
                  Row(
                    children: [
                      _HeroStat(
                        label: l10n.debtsOverdue,
                        value: sum(overdue.map((d) => d.nextAmount ?? d.rest))
                            .format(),
                        color: OrdoColors.dangerOnDark,
                      ),
                      _HeroStat(
                        label: l10n.debtsToday,
                        value: sum(dueToday.map((d) => d.nextAmount ?? d.rest))
                            .format(),
                        color: OrdoColors.accent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: OrdoSegmentedControl<_DebtFilter>(
                segments: [
                  OrdoSegment(value: _DebtFilter.all, label: l10n.debtsTabAll),
                  OrdoSegment(
                    value: _DebtFilter.overdue,
                    label: l10n.debtsTabOverdue,
                  ),
                  OrdoSegment(
                    value: _DebtFilter.today,
                    label: l10n.debtsTabToday,
                  ),
                ],
                selected: _filter,
                onChanged: (f) => setState(() => _filter = f),
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            if (shown.isEmpty)
              OrdoEmptyState(
                icon: Icons.handshake_outlined,
                title: l10n.debtsEmpty,
              )
            else
              OrdoGroup(
                children: [
                  for (final debt in shown) _DebtTile(debt: debt, today: today),
                ],
              ),
            const FloorPayablesSection(),
          ],
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const new({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: OrdoTypography.footnote.copyWith(
            color: OrdoColors.onPrimaryMuted,
          ),
        ),
        Text(value, style: OrdoTypography.head.copyWith(color: color)),
      ],
    ),
  );
}

/// Должник: имя, что купил, сколько осталось и «Напомнить» прямо в строке.
class _DebtTile extends ConsumerWidget {
  const new({required this.debt, required this.today});

  final DebtSummary debt;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final overdue = debt.overdue(today);
    final dueToday = debt.dueToday(today);
    final material = MaterialLocalizations.of(context);
    final badge = overdue
        ? OrdoBadge(l10n.debtStatusOverdue, tone: OrdoBadgeTone.danger)
        : dueToday
        ? OrdoBadge(l10n.debtStatusToday, tone: OrdoBadgeTone.warning)
        : null;
    final progress = debt.principal.amountMinor == 0
        ? 0.0
        : debt.paid.amountMinor / debt.principal.amountMinor;

    return OrdoRow(
      leading: OrdoAvatar(debt.customerName),
      title: debt.customerName,
      subtitle: [
        ?debt.item,
        if (debt.installment) l10n.debtSteps(debt.paidSteps, debt.totalSteps),
        if (debt.nextDue case final due?)
          l10n.moneyNextDue(material.formatShortDate(due)),
      ].join(' · '),
      onTap: () => _pay(context, ref),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            debt.rest.format(),
            style: OrdoTypography.head.copyWith(
              color: overdue ? OrdoColors.danger : OrdoColors.graphite,
            ),
          ),
          if (badge != null) ...[
            const SizedBox(height: OrdoSpacing.xxs),
            badge,
          ],
        ],
      ),
      below: Padding(
        padding: const EdgeInsets.only(top: OrdoSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: OrdoRadii.pillAll,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: OrdoColors.surfaceSunken,
                  color: overdue ? OrdoColors.danger : OrdoColors.primary,
                ),
              ),
            ),
            const SizedBox(width: OrdoSpacing.md),
            OrdoButton.small(
              label: l10n.debtRemind,
              icon: Icons.chat_outlined,
              onPressed: () => _remind(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _remind(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final phone = debt.customerPhone;
    if (phone == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.debtNoPhone)));
      return;
    }
    await openWhatsApp(
      phone,
      l10n.debtReminderText(
        debt.customerName,
        (debt.nextAmount ?? debt.rest).format(),
      ),
    );
  }

  Future<void> _pay(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showDebtPaymentSheet(context, debt);
    if (picked == null || !context.mounted) return;
    final (method, amount) = picked;
    final result = await ref
        .read(saleRepositoryProvider)
        .payDebt(debt.id, method, amount);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.debtPaid,
          Err(:final failure) => saleFailureText(l10n, failure),
        }),
      ),
    );
  }
}
