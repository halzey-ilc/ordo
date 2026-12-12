import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/reports_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String reportPeriodName(AppLocalizations l10n, ReportPeriod? period) =>
    switch (period) {
      ReportPeriod.day => l10n.reportsPeriodDay,
      ReportPeriod.week => l10n.reportsPeriodWeek,
      ReportPeriod.month => l10n.reportsPeriodMonth,
      null => l10n.reportsPeriodCustom,
    };

/// Вывод словами, три числа и столбики по дням.
class ReportSummary extends StatelessWidget {
  const new({
    required this.stats,
    required this.from,
    required this.period,
    super.key,
  });

  final SalesStats stats;
  final DateTime from;
  final ReportPeriod? period;

  /// Номер лучшего дня. `null` — день один или продаж не было.
  int? get _best {
    if (stats.daily.length < 2) return null;
    final top = stats.daily.reduce(math.max);
    return top == 0 ? null : stats.daily.indexOf(top);
  }

  /// «Неделя лучше прошлой на 12%.»: процент цветом, знак ещё и словом.
  List<InlineSpan> _headline(AppLocalizations l10n, int? change, String name) {
    if (change == null) return [TextSpan(text: '${l10n.reportsNoBefore}.')];
    if (change == 0) return [TextSpan(text: '${l10n.reportsSame(name)}.')];
    final up = change > 0;
    return [
      TextSpan(
        text: switch (period) {
          ReportPeriod.day =>
            up ? l10n.reportsHeadDay : l10n.reportsHeadDayWorse,
          ReportPeriod.week =>
            up ? l10n.reportsHeadWeek : l10n.reportsHeadWeekWorse,
          ReportPeriod.month =>
            up ? l10n.reportsHeadMonth : l10n.reportsHeadMonthWorse,
          null => up ? l10n.reportsHeadCustom : l10n.reportsHeadCustomWorse,
        },
      ),
      TextSpan(
        text: ' ${l10n.reportsHeadPercent(change.abs())}',
        style: TextStyle(color: up ? OrdoColors.success : OrdoColors.danger),
      ),
      const TextSpan(text: '.'),
    ];
  }

  /// «Рекорд» — только если день сильнее и всего прошлого периода.
  String _bestDay(AppLocalizations l10n, int best) {
    final at = from.add(Duration(days: best));
    final day = DateFormat(
      stats.daily.length <= 7 ? 'EEEE' : 'd MMMM',
      'ru',
    ).format(at);
    final record =
        stats.previousDaily.any((v) => v > 0) &&
        stats.previousDaily.every((v) => v < stats.daily[best]);
    return record
        ? ' ${l10n.reportsRecord(toBeginningOfSentenceCase(day))}'
        : ' ${l10n.reportsBest(day)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final change = revenueChangePercent(stats);
    final name = reportPeriodName(l10n, period);
    final best = _best;
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                ..._headline(l10n, change, name),
                if (best != null) TextSpan(text: _bestDay(l10n, best)),
              ],
            ),
            style: OrdoTypography.title2,
          ),
          const SizedBox(height: OrdoSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(
                label: l10n.reportsRevenue,
                value: stats.revenue.format(),
                flex: 4,
              ),
              if (stats.profit case final profit?)
                _Stat(
                  label: l10n.homeProfit,
                  value: profit.format(),
                  flex: 4,
                  color: OrdoColors.success,
                ),
              _Stat(label: l10n.homeChecks, value: '${stats.checks}', flex: 2),
            ],
          ),
          if (stats.daily.length > 1) ...[
            const SizedBox(height: OrdoSpacing.lg),
            SizedBox(
              height: 132,
              child: ReportBars(stats: stats, from: from, best: best),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Wrap(
              spacing: OrdoSpacing.md,
              children: [
                _Legend(color: OrdoColors.primary, label: l10n.reportsThis),
                if (stats.previousDaily.any((v) => v > 0))
                  _Legend(color: OrdoColors.border, label: l10n.reportsPast),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.flex,
    this.color,
  });

  final String label;
  final String value;
  final int flex;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
        ),
        // Крупные суммы ужимаем, а не обрезаем: в деньгах важна каждая цифра.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: OrdoTypography.head.copyWith(color: color)),
        ),
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const new({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: OrdoSpacing.xs),
      Text(
        label,
        style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
      ),
    ],
  );
}

/// Столбики: прошлый период бледным позади, лучший день шафраном.
class ReportBars extends StatelessWidget {
  const new({
    required this.stats,
    required this.from,
    required this.best,
    super.key,
  });

  final SalesStats stats;
  final DateTime from;
  final int? best;

  @override
  Widget build(BuildContext context) {
    final past = stats.previousDaily;
    final top = [1, ...stats.daily, ...past].reduce(math.max);
    final count = stats.daily.length;
    final weekday = DateFormat('EE', 'ru');
    Widget bar(int value, {Gradient? gradient, Color? color}) =>
        FractionallySizedBox(
          heightFactor: math.max(0.03, value / top),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: gradient,
              color: color,
              borderRadius: BorderRadius.circular(count > 10 ? 2 : 7),
            ),
            child: const SizedBox.expand(),
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: count > 10 ? 1 : 4),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        if (i < past.length)
                          bar(past[i], color: OrdoColors.border),
                        FractionallySizedBox(
                          widthFactor: 0.72,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: bar(
                              stats.daily[i],
                              gradient: i == best
                                  ? OrdoGradients.accent
                                  : OrdoGradients.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (count <= 10) ...[
                    const SizedBox(height: OrdoSpacing.xs),
                    Text(
                      weekday.format(from.add(Duration(days: i))),
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
