import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/reports_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Tab { products, sellers, payments }

/// «Товары | Продавцы | Оплата»: места, полосы и суммы (F-09).
class ReportLeadersCard extends StatefulWidget {
  const new({required this.leaders, required this.period, super.key});

  final SalesLeaders leaders;
  final ReportPeriod period;

  @override
  State<ReportLeadersCard> createState() => _ReportLeadersCardState();
}

class _ReportLeadersCardState extends State<ReportLeadersCard> {
  _Tab _tab = _Tab.products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = widget.leaders;
    final rows = <({String name, String? note, bool alarm, Money sum})>[
      ...switch (_tab) {
        _Tab.products => [
          for (final p in data.products)
            (
              name: p.name.isEmpty ? l10n.reportsUnknownItem : p.name,
              note: l10n.reportsQty(p.qty),
              alarm: false,
              sum: p.revenue,
            ),
        ],
        _Tab.sellers => [
          for (final s in data.sellers)
            (
              name: s.name ?? l10n.reportsNoName,
              note: s.refunds == 0
                  ? l10n.reportsChecks(s.checks)
                  : _refunds(l10n, s.refunds),
              alarm: s.refunds > 0,
              sum: s.revenue,
            ),
        ],
        _Tab.payments => [
          for (final e in data.payments.entries)
            (
              name: paymentLabel(l10n, e.key),
              note: null,
              alarm: false,
              sum: e.value,
            ),
        ],
      },
    ];
    final top = rows.isEmpty ? 0 : rows.first.sum.amountMinor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrdoSegmentedControl<_Tab>(
          segments: [
            OrdoSegment(value: _Tab.products, label: l10n.reportsTabProducts),
            OrdoSegment(value: _Tab.sellers, label: l10n.reportsTabSellers),
            OrdoSegment(value: _Tab.payments, label: l10n.reportsTabPayments),
          ],
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.xl),
            child: Text(
              l10n.reportsEmpty,
              textAlign: TextAlign.center,
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
          )
        else
          OrdoGroup(
            margin: EdgeInsets.zero,
            children: [
              for (final (i, row) in rows.indexed)
                _LeaderRow(
                  place: i + 1,
                  name: row.name,
                  note: row.note,
                  alarm: row.alarm,
                  sum: row.sum,
                  share: top <= 0 ? 0 : row.sum.amountMinor / top,
                ),
            ],
          ),
      ],
    );
  }

  String _refunds(AppLocalizations l10n, int count) => switch (widget.period) {
    ReportPeriod.day => l10n.reportsRefundsDay(count),
    ReportPeriod.week => l10n.reportsRefundsWeek(count),
    ReportPeriod.month => l10n.reportsRefundsMonth(count),
  };
}

class _LeaderRow extends StatelessWidget {
  const new({
    required this.place,
    required this.name,
    required this.note,
    required this.alarm,
    required this.sum,
    required this.share,
  });

  final int place;
  final String name;
  final String? note;
  final bool alarm;
  final Money sum;

  /// Длина полосы относительно первого места.
  final double share;

  @override
  Widget build(BuildContext context) {
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: OrdoSpacing.xl,
            child: Text('$place', style: muted),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(name, style: OrdoTypography.callout)),
                    const SizedBox(width: OrdoSpacing.sm),
                    Text(sum.format(), style: OrdoTypography.label),
                  ],
                ),
                const SizedBox(height: OrdoSpacing.xs + 2),
                Row(
                  children: [
                    Expanded(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: share.clamp(0.02, 1),
                        child: Container(
                          height: 5,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                OrdoColors.primary,
                                OrdoColors.primarySoft,
                              ],
                            ),
                            borderRadius: OrdoRadii.pillAll,
                          ),
                        ),
                      ),
                    ),
                    if (note case final text?) ...[
                      const SizedBox(width: OrdoSpacing.sm),
                      Text(
                        text,
                        style: alarm
                            ? muted.copyWith(color: OrdoColors.danger)
                            : muted,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
