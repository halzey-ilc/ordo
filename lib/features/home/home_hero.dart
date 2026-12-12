import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Выручка дня: сумма, семь последних дней, продажи и живая сверка кассы.
/// Касание открывает аналитику.
class HomeHero extends ConsumerWidget {
  const new({
    required this.stats,
    required this.daily,
    required this.onTap,
    super.key,
  });

  final SalesStats? stats;

  /// Выручка за 7 дней, последний — сегодня.
  final List<int>? daily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = stats;
    final delta = _delta(s);
    final shift = ref.watch(currentShiftProvider).value;
    final summary = shift == null
        ? null
        : ref.watch(shiftSummaryProvider(shift)).value;
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      child: Semantics(
        hint: l10n.analyticsTitle,
        child: OrdoCard(
          onTap: onTap,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.reportsRevenue,
                      style: OrdoTypography.subhead.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ),
                  if (delta != null)
                    OrdoBadge(
                      delta.text,
                      tone: delta.down
                          ? OrdoBadgeTone.danger
                          : OrdoBadgeTone.success,
                    ),
                ],
              ),
              const SizedBox(height: OrdoSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: OrdoAmount(
                  s?.revenue ?? const Money.zero(Currency.kgs),
                  style: OrdoTypography.display,
                  mutedCurrency: true,
                ),
              ),
              if (daily case final values? when values.length > 1) ...[
                const SizedBox(height: OrdoSpacing.md),
                _WeekBars(values: values),
              ],
              const SizedBox(height: OrdoSpacing.lg),
              const Divider(),
              const SizedBox(height: OrdoSpacing.md),
              Row(
                children: [
                  _Figure(label: l10n.homeChecks, value: '${s?.checks ?? 0}'),
                  _Figure(
                    label: l10n.homeAverage,
                    // Тыйыны среднего чека никому не нужны.
                    value: switch (s?.averageCheck) {
                      final avg? => Money.major(
                        avg.amountMinor ~/ avg.currency.minorPerMajor,
                        avg.currency,
                      ).format(),
                      null => '—',
                    },
                  ),
                  _Figure(
                    label: l10n.homeProfit,
                    value: s?.profit?.format() ?? '—',
                  ),
                ],
              ),
              const SizedBox(height: OrdoSpacing.lg),
              Row(
                children: [
                  Icon(
                    shift == null
                        ? OrdoIcons.lockClockOutlined
                        : OrdoIcons.checkCircle,
                    size: 20,
                    color: shift == null
                        ? OrdoColors.warning
                        : OrdoColors.success,
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: Text(
                      shift == null
                          ? l10n.homeNoShiftHint
                          : summary == null
                          ? l10n.homeCashOk
                          : l10n.homeCashExpected(
                              summary.expectedCash.format(),
                            ),
                      style: muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static ({String text, bool down})? _delta(SalesStats? s) {
    final before = s?.previousRevenue?.amountMinor ?? 0;
    if (s == null || before == 0) return null;
    final pct = ((s.revenue.amountMinor - before) * 100 / before).round();
    return (text: pct < 0 ? '↓ ${-pct}%' : '↑ $pct%', down: pct < 0);
  }
}

/// Семь дней столбиками, сегодня — бирюзовый. Вырастают при появлении.
class _WeekBars extends StatelessWidget {
  const new({required this.values});

  final List<int> values;

  static const double _height = 46;

  @override
  Widget build(BuildContext context) {
    final top = values.fold(1, math.max);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: OrdoMotion.of(context, OrdoMotion.slow),
        curve: OrdoMotion.curve,
        builder: (context, t, _) => SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 6,
            children: [
              for (final (i, value) in values.indexed)
                Expanded(
                  child: Container(
                    height: math.max(6, _height * t * value / top),
                    decoration: BoxDecoration(
                      color: i == values.length - 1
                          ? OrdoColors.primary
                          : OrdoColors.primaryContainer,
                      borderRadius: const BorderRadius.all(Radius.circular(6)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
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
          style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.label,
        ),
      ],
    ),
  );
}
