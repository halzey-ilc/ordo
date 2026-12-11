import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/report_leaders.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reports_screen.g.dart';

/// Период отчёта: число дней, заканчивающихся сегодня.
enum ReportPeriod {
  day(1),
  week(7),
  month(30);

  new(this.days);

  final int days;
}

@riverpod
Stream<SalesStats> reportStats(Ref ref, ReportPeriod period) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref
      .watch(saleRepositoryProvider)
      .watchStats(
        from: today.subtract(Duration(days: period.days - 1)),
        days: period.days,
      );
}

@riverpod
Stream<SalesLeaders> reportLeaders(Ref ref, ReportPeriod period) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref
      .watch(saleRepositoryProvider)
      .watchLeaders(from: today.subtract(Duration(days: period.days - 1)));
}

/// Изменение выручки к прошлому такому же периоду, в процентах.
/// `null` — сравнивать не с чем.
int? revenueChangePercent(SalesStats stats) {
  final previous = stats.previousRevenue?.amountMinor ?? 0;
  if (previous == 0) return null;
  return ((stats.revenue.amountMinor - previous) * 100 / previous).round();
}

/// Отчёты: выручка, прибыль, чеки и средний чек за день, неделю или месяц,
/// с разбивкой по дням.
class ReportsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(reportStatsProvider(_period)).value;
    final leaders = ref.watch(reportLeadersProvider(_period)).value;
    final change = stats == null ? null : revenueChangePercent(stats);
    final onDark = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(title: Text(l10n.reportsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          OrdoSpacing.sm,
          OrdoSpacing.lg,
          OrdoSpacing.xl,
        ),
        children: [
          OrdoSegmentedControl<ReportPeriod>(
            segments: [
              OrdoSegment(value: ReportPeriod.day, label: l10n.reportsDay),
              OrdoSegment(value: ReportPeriod.week, label: l10n.reportsWeek),
              OrdoSegment(value: ReportPeriod.month, label: l10n.reportsMonth),
            ],
            selected: _period,
            onChanged: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          Container(
            padding: const EdgeInsets.all(OrdoSpacing.xlg),
            decoration: const BoxDecoration(
              color: OrdoColors.primary,
              borderRadius: OrdoRadii.heroAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reportsRevenue, style: onDark),
                Text(
                  (stats?.revenue ?? const Money.zero(Currency.kgs)).format(),
                  style: OrdoTypography.display.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
                Text(
                  change == null
                      ? l10n.reportsNoPrevious
                      : l10n.reportsVsPrevious(
                          '${change > 0 ? '+' : ''}$change%',
                        ),
                  style: onDark.copyWith(
                    color: change == null
                        ? OrdoColors.onPrimaryMuted
                        : change < 0
                        ? OrdoColors.dangerOnDark
                        : OrdoColors.accent,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.lg),
                Row(
                  children: [
                    _Stat(
                      label: l10n.homeProfitShort,
                      value: stats?.profit?.format() ?? '—',
                    ),
                    _Stat(
                      label: l10n.homeChecksShort,
                      value: '${stats?.checks ?? 0}',
                    ),
                    _Stat(
                      label: l10n.homeAverageShort,
                      value: stats?.averageCheck?.format() ?? '—',
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (stats != null && stats.daily.length > 1) ...[
            OrdoSectionHeader(l10n.reportsByDay),
            Container(
              height: 160,
              padding: const EdgeInsets.all(OrdoSpacing.lg),
              decoration: const BoxDecoration(
                color: OrdoColors.surface,
                borderRadius: OrdoRadii.lgAll,
              ),
              child: _Bars(values: stats.daily),
            ),
          ],
          if (leaders != null && leaders.products.isNotEmpty) ...[
            OrdoSectionHeader(l10n.reportsTopProducts),
            ReportTopProducts(products: leaders.products),
          ],
          if (leaders != null && leaders.sellers.isNotEmpty) ...[
            OrdoSectionHeader(l10n.reportsTopSellers),
            ReportTopSellers(sellers: leaders.sellers, period: _period),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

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
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.head.copyWith(color: OrdoColors.onGraphite),
        ),
      ],
    ),
  );
}

/// Столбики выручки по дням; последний (сегодня) выделен акцентом.
class _Bars extends StatelessWidget {
  const new({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final top = math.max(1, values.fold(0, math.max));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: values.length > 10 ? 1 : 4,
              ),
              child: FractionallySizedBox(
                heightFactor: math.max(0.03, values[i] / top),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == values.length - 1
                        ? OrdoColors.accent
                        : OrdoColors.primary,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
