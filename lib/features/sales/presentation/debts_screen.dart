import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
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

/// Долги и рассрочки: кто сколько должен, просрочки, платежи сегодня.
class DebtsScreen extends ConsumerStatefulWidget {
  const new({super.key});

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

    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        titleSpacing: OrdoSpacing.screen,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.debtsTitle, style: OrdoTypography.title),
            Text(
              l10n.debtsClients(clients),
              style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
            ),
          ],
        ),
      ),
      body: OrdoLazyList(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          OrdoSpacing.xs,
          OrdoSpacing.screen,
          OrdoSpacing.xl,
        ),
        header: [
          Container(
            padding: const EdgeInsets.all(OrdoSpacing.lg),
            decoration: const BoxDecoration(
              color: OrdoColors.graphite,
              borderRadius: OrdoRadii.xlAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.debtsToReceive,
                  style: OrdoTypography.caption.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.xxs),
                Text(
                  sum(debts.map((d) => d.rest)).format(),
                  style: OrdoTypography.headline.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.md),
                Row(
                  children: [
                    _DarkStat(
                      label: l10n.debtsOverdue,
                      value: sum(overdue.map((d) => d.nextAmount ?? d.rest))
                          .format(),
                      color: OrdoColors.danger,
                    ),
                    _DarkStat(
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
          const SizedBox(height: OrdoSpacing.md),
          OrdoSegmentedControl<_DebtFilter>(
            segments: [
              OrdoSegment(value: _DebtFilter.all, label: l10n.debtsTabAll),
              OrdoSegment(
                value: _DebtFilter.overdue,
                label: l10n.debtsTabOverdue,
              ),
              OrdoSegment(value: _DebtFilter.today, label: l10n.debtsTabToday),
            ],
            selected: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: OrdoSpacing.md),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(OrdoSpacing.xl),
              child: Text(
                l10n.debtsEmpty,
                textAlign: TextAlign.center,
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
            ),
        ],
        itemCount: shown.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
          child: _DebtTile(debt: shown[i], today: today),
        ),
      ),
    );
  }
}

class _DarkStat extends StatelessWidget {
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
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        Text(value, style: OrdoTypography.amountSmall.copyWith(color: color)),
      ],
    ),
  );
}

class _DebtTile extends ConsumerWidget {
  const new({required this.debt, required this.today});

  final DebtSummary debt;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final overdue = debt.overdue(today);
    final dueToday = debt.dueToday(today);
    final (status, color) = overdue
        ? (l10n.debtStatusOverdue, OrdoColors.danger)
        : dueToday
        ? (l10n.debtStatusToday, OrdoColors.warning)
        : (l10n.debtStatusOk, OrdoColors.success);
    final progress = debt.principal.amountMinor == 0
        ? 0.0
        : debt.paid.amountMinor / debt.principal.amountMinor;
    final initials = debt.customerName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    final material = MaterialLocalizations.of(context);

    return OrdoCard(
      onTap: () => _pay(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: OrdoColors.surfaceSunken,
                foregroundColor: OrdoColors.graphite,
                child: Text(initials, style: OrdoTypography.label),
              ),
              const SizedBox(width: OrdoSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(debt.customerName, style: OrdoTypography.label),
                    Text(
                      [
                        ?debt.item,
                        if (debt.installment)
                          l10n.debtSteps(debt.paidSteps, debt.totalSteps),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrdoTypography.caption.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.sm,
                  vertical: OrdoSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: OrdoRadii.pillAll,
                ),
                child: Text(
                  status,
                  style: OrdoTypography.caption.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          ClipRRect(
            borderRadius: OrdoRadii.pillAll,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: OrdoColors.surfaceSunken,
              color: overdue ? OrdoColors.danger : OrdoColors.graphite,
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.debtRestOf(
                        debt.rest.format(),
                        debt.principal.format(),
                      ),
                      style: OrdoTypography.bodySmall,
                    ),
                    if (debt.nextDue case final due?)
                      Text(
                        l10n.debtNextDue(material.formatShortDate(due)),
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _remind(context),
                child: Text(l10n.debtRemind),
              ),
            ],
          ),
        ],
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
