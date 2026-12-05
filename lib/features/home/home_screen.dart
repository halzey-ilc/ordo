import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_screen.g.dart';

/// Итоги за сегодня (`week == false`) или за 7 дней.
@riverpod
Stream<SalesStats> homeStats(Ref ref, {required bool week}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final days = week ? 7 : 1;
  return ref
      .watch(saleRepositoryProvider)
      .watchStats(
        from: today.subtract(Duration(days: days - 1)),
        days: days,
      );
}

@riverpod
Stream<List<ShiftAlert>> shiftAlerts(Ref ref) =>
    ref.watch(saleRepositoryProvider).watchAlerts();

/// Главная: выручка, быстрые действия, контроль смены.
class HomeScreen extends ConsumerStatefulWidget {
  const new({
    required this.onSale,
    required this.onReceipt,
    required this.onTradeIn,
    required this.onDebts,
    required this.onMarket,
    super.key,
  });

  final VoidCallback onSale;
  final VoidCallback onReceipt;
  final VoidCallback onTradeIn;
  final VoidCallback onDebts;

  /// Витрина магазина на Ordo Market.
  final VoidCallback onMarket;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _week = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.homeMorning
        : hour < 18
        ? l10n.homeDay
        : l10n.homeEvening;
    final stats = ref.watch(homeStatsProvider(week: _week)).value;
    final alerts = ref.watch(shiftAlertsProvider).value ?? const [];

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            Text(greeting, style: OrdoTypography.headline),
            if (location != null)
              Text(
                location.name,
                style: OrdoTypography.bodySmall.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
            const SizedBox(height: OrdoSpacing.xs),
            const SyncStatusBar(),
            const SizedBox(height: OrdoSpacing.md),
            _RevenueCard(
              stats: stats,
              week: _week,
              onWeek: (week) => setState(() => _week = week),
            ),
            const SizedBox(height: OrdoSpacing.md),
            ShiftCard(
              onHistory: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SalesHistoryScreen(),
                ),
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            Row(
              children: [
                _Action(
                  icon: Icons.point_of_sale,
                  label: l10n.homeSale,
                  onTap: widget.onSale,
                  accent: true,
                ),
                _Action(
                  icon: Icons.qr_code_scanner,
                  label: l10n.homeReceipt,
                  onTap: widget.onReceipt,
                ),
                _Action(
                  icon: Icons.swap_horiz,
                  label: l10n.homeTradeIn,
                  onTap: widget.onTradeIn,
                ),
                _Action(
                  icon: Icons.account_balance_wallet_outlined,
                  label: l10n.homeDebts,
                  onTap: widget.onDebts,
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shield_outlined, size: 20),
                      const SizedBox(width: OrdoSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.homeControl,
                          style: OrdoTypography.subtitle,
                        ),
                      ),
                      if (alerts.isNotEmpty)
                        Badge.count(
                          count: alerts.length,
                          backgroundColor: OrdoColors.danger,
                        ),
                    ],
                  ),
                  const SizedBox(height: OrdoSpacing.sm),
                  if (alerts.isEmpty)
                    Text(
                      l10n.homeControlEmpty,
                      style: OrdoTypography.bodySmall.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  for (final alert in alerts.take(5)) _AlertRow(alert: alert),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoCard(
              onTap: widget.onMarket,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: OrdoColors.lime,
                      borderRadius: OrdoRadii.mdAll,
                    ),
                    child: const Icon(Icons.storefront_outlined),
                  ),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.homeMarket, style: OrdoTypography.label),
                        Text(
                          l10n.homeMarketText,
                          style: OrdoTypography.caption.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  const new({required this.stats, required this.week, required this.onWeek});

  final SalesStats? stats;
  final bool week;
  final ValueChanged<bool> onWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = stats;
    final delta = _delta(s);
    final muted = OrdoTypography.caption.copyWith(color: OrdoColors.muted);
    return Container(
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.graphite,
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.homeRevenue, style: muted)),
              _Toggle(
                labels: [l10n.homeToday, l10n.homeWeek],
                index: week ? 1 : 0,
                onChanged: (i) => onWeek(i == 1),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.xs),
          Text(
            (s?.revenue ?? const Money.zero(Currency.kgs)).format(),
            style: OrdoTypography.headline.copyWith(
              color: OrdoColors.onGraphite,
            ),
          ),
          if (delta != null) ...[
            const SizedBox(height: OrdoSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.sm,
                  vertical: OrdoSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color:
                      (delta.startsWith('−')
                              ? OrdoColors.danger
                              : OrdoColors.lime)
                          .withValues(alpha: 0.18),
                  borderRadius: OrdoRadii.pillAll,
                ),
                child: Text(
                  week
                      ? l10n.homeVsLastWeek(delta)
                      : l10n.homeVsYesterday(delta),
                  style: OrdoTypography.caption.copyWith(
                    color: delta.startsWith('−')
                        ? OrdoColors.danger
                        : OrdoColors.lime,
                  ),
                ),
              ),
            ),
          ],
          if (week && s != null) ...[
            const SizedBox(height: OrdoSpacing.md),
            SizedBox(
              height: 48,
              child: CustomPaint(painter: _Sparkline(s.daily)),
            ),
          ],
          const SizedBox(height: OrdoSpacing.md),
          Row(
            children: [
              _Tile(label: l10n.homeProfit, value: s?.profit?.format() ?? '—'),
              _Tile(label: l10n.homeChecks, value: '${s?.checks ?? 0}'),
              _Tile(
                label: l10n.homeAverage,
                value: s?.averageCheck?.format() ?? '—',
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String? _delta(SalesStats? s) {
    final before = s?.previousRevenue?.amountMinor ?? 0;
    if (s == null || before == 0) return null;
    final pct = ((s.revenue.amountMinor - before) * 100 / before).round();
    return pct < 0 ? '−${-pct}%' : '+$pct%';
  }
}

class _Toggle extends StatelessWidget {
  const new({
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: OrdoColors.onGraphite.withValues(alpha: 0.08),
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, label) in labels.indexed)
          Pressable(
            onPressed: () => onChanged(i),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.sm,
                vertical: OrdoSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: i == index ? OrdoColors.lime : OrdoColors.transparent,
                borderRadius: OrdoRadii.pillAll,
              ),
              child: Text(
                label,
                style: OrdoTypography.caption.copyWith(
                  color: i == index
                      ? OrdoColors.graphite
                      : OrdoColors.onGraphite,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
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
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.xxs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.amountSmall.copyWith(
            color: OrdoColors.onGraphite,
          ),
        ),
      ],
    ),
  );
}

class _Sparkline extends CustomPainter {
  new(this.values);

  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final max = values.fold(1, (m, v) => v > m ? v : m);
    final path = Path();
    for (final (i, v) in values.indexed) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - size.height * v / max;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = OrdoColors.lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Sparkline old) => old.values != values;
}

class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xxs),
      child: Pressable(
        onPressed: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.md),
          decoration: BoxDecoration(
            color: accent ? OrdoColors.lime : OrdoColors.surface,
            borderRadius: OrdoRadii.lgAll,
          ),
          child: Column(
            children: [
              Icon(icon, color: OrdoColors.graphite),
              const SizedBox(height: OrdoSpacing.xs),
              Text(label, style: OrdoTypography.caption),
            ],
          ),
        ),
      ),
    ),
  );
}

class _AlertRow extends StatelessWidget {
  const new({required this.alert});

  final ShiftAlert alert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (alert.kind) {
      'serial_sold_twice' => l10n.alertSerialSoldTwice,
      'sale_cancelled_after_payment' => l10n.alertSaleCancelled,
      'discount_over_limit' => l10n.alertDiscountOver,
      'price_below_min' => l10n.alertBelowMin,
      'cash_mismatch' => l10n.alertCashMismatch,
      _ => l10n.alertOther,
    };
    final critical = alert.severity == 'critical';
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(alert.createdAt.toLocal()));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: critical ? OrdoColors.danger : OrdoColors.warning,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: OrdoSpacing.sm),
          Expanded(child: Text(text, style: OrdoTypography.bodySmall)),
          Text(
            time,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
        ],
      ),
    );
  }
}
