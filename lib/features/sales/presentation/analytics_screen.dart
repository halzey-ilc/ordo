import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/reports_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Живая аналитика: каждый товар — пузырь по доле в выручке. Пузыри можно
/// толкать и бросать, касание показывает сумму и штуки.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const new({required this.onReport, super.key});

  final VoidCallback onReport;

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  ReportPeriod _period = ReportPeriod.week;
  int _selected = 0;

  /// Товары периода и «Остальное»: вместе ровно выручка строк чеков.
  List<TopProduct> _items(
    AppLocalizations l10n,
    SalesStats? stats,
    SalesLeaders? leaders,
  ) {
    final products = leaders?.products ?? const <TopProduct>[];
    if (products.isEmpty) return const [];
    final known = Money.sum(products.map((p) => p.revenue), Currency.kgs);
    final rest = (stats?.revenue ?? known) - known;
    return [
      ...products,
      if (rest.isPositive)
        TopProduct(name: l10n.analyticsOther, qty: 0, revenue: rest),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(reportStatsProvider(_period)).value;
    final leaders = ref.watch(reportLeadersProvider(_period)).value;
    final items = _items(l10n, stats, leaders);
    final total = items.fold<int>(0, (sum, i) => sum + i.revenue.amountMinor);
    final selected = items.isEmpty ? 0 : _selected.clamp(0, items.length - 1);
    final change = stats == null ? null : revenueChangePercent(stats);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.md,
                OrdoSpacing.sm,
                OrdoSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  OrdoCircleButton(
                    icon: OrdoIcons.chevronLeft,
                    semanticLabel: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: OrdoSegmentedControl<ReportPeriod>(
                      segments: [
                        OrdoSegment(
                          value: ReportPeriod.day,
                          label: l10n.reportsDay,
                        ),
                        OrdoSegment(
                          value: ReportPeriod.week,
                          label: l10n.reportsWeek,
                        ),
                        OrdoSegment(
                          value: ReportPeriod.month,
                          label: l10n.reportsMonth,
                        ),
                      ],
                      selected: _period,
                      onChanged: (p) => setState(() => _period = p),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xlg,
                OrdoSpacing.lg,
                OrdoSpacing.xlg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reportsRevenue,
                    style: OrdoTypography.subhead.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  OrdoAmount(
                    stats?.revenue ?? const Money.zero(Currency.kgs),
                    style: OrdoTypography.display,
                  ),
                  Text(
                    change == null
                        ? l10n.reportsNoPrevious
                        : l10n.reportsVsPrevious(
                            '${change > 0 ? '+' : ''}$change%',
                          ),
                    style: OrdoTypography.footnote.copyWith(
                      color: change == null
                          ? OrdoColors.muted
                          : change < 0
                          ? OrdoColors.danger
                          : OrdoColors.success,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? OrdoEmptyState(
                      icon: OrdoIcons.bubbleChartOutlined,
                      title: leaders == null ? '' : l10n.analyticsEmpty,
                    )
                  : OrdoBubbles(
                      bubbles: [
                        for (final item in items)
                          OrdoBubble(
                            label: _name(l10n, item),
                            share: total == 0
                                ? 0
                                : item.revenue.amountMinor / total,
                          ),
                      ],
                      selected: selected,
                      onSelected: (i) => setState(() => _selected = i),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                0,
                OrdoSpacing.lg,
                OrdoSpacing.lg,
              ),
              child: OrdoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (items.isNotEmpty) ...[
                      _Detail(
                        name: _name(l10n, items[selected]),
                        product: items[selected],
                      ),
                      const SizedBox(height: OrdoSpacing.md),
                    ],
                    OrdoButton(
                      label: l10n.analyticsReport,
                      onPressed: widget.onReport,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _name(AppLocalizations l10n, TopProduct product) =>
      product.name.isEmpty ? l10n.reportsUnknownItem : product.name;
}

class _Detail extends ConsumerWidget {
  const new({required this.name, required this.product});

  final String name;
  final TopProduct product;

  static String _advice(AppLocalizations l10n, StockAdvice advice) =>
      switch (advice) {
        (left: 0, days: _, :final order) => l10n.analyticsOut(order),
        (:final left, :final days, order: 0) => l10n.analyticsEnough(
          left,
          days,
        ),
        (:final left, :final days, :final order) => l10n.analyticsOrder(
          left,
          days,
          order,
        ),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final qty = product.qty;
    final advice = ref.watch(
      stockAdviceProvider(product.product ?? product.name),
    );
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(name, style: OrdoTypography.head)),
              const SizedBox(width: OrdoSpacing.md),
              Text(product.revenue.format(), style: OrdoTypography.head),
            ],
          ),
          if (qty > 0)
            Text(
              l10n.analyticsTip(
                '$qty',
                Money(
                  // Средняя цена до целого сома: тыйыны тут шум.
                  product.revenue.amountMinor ~/ qty ~/ 100 * 100,
                  product.revenue.currency,
                ).format(),
              ),
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
          if (advice != null)
            Text(
              // Запас общий на все цвета и память: называем товар.
              '${product.product ?? product.name}. '
              '${_advice(l10n, advice)}',
              style: OrdoTypography.subhead.copyWith(
                color: advice.order > 0
                    ? OrdoColors.warning
                    : OrdoColors.success,
              ),
            ),
        ],
      ),
    );
  }
}
