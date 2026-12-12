import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/report_export.dart';
import 'package:ordo/features/sales/presentation/report_leaders.dart';
import 'package:ordo/features/sales/presentation/report_summary.dart';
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

/// Свой период: [days] дней с [from].
@riverpod
Stream<SalesStats> rangeStats(Ref ref, DateTime from, int days) =>
    ref.watch(saleRepositoryProvider).watchStats(from: from, days: days);

@riverpod
Stream<SalesLeaders> rangeLeaders(Ref ref, DateTime from, int days) => ref
    .watch(saleRepositoryProvider)
    .watchLeaders(
      from: from,
      to: from.add(Duration(days: days)),
    );

/// Изменение выручки к прошлому такому же периоду, в процентах.
/// `null` — сравнивать не с чем.
int? revenueChangePercent(SalesStats stats) {
  final previous = stats.previousRevenue?.amountMinor ?? 0;
  if (previous == 0) return null;
  return ((stats.revenue.amountMinor - previous) * 100 / previous).round();
}

/// Отчёты: вывод словами, выручка по дням рядом с прошлым периодом, товары,
/// продавцы, оплата и выгрузка.
class ReportsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  /// `null` — свой период из [_custom].
  ReportPeriod? _period = ReportPeriod.week;
  DateTimeRange? _custom;

  Future<void> _select(ReportPeriod? period) async {
    if (period != null) {
      setState(() => _period = period);
      return;
    }
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: _custom,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _period = null;
      _custom = picked;
    });
  }

  (DateTime, int) get _range {
    if ((_period, _custom) case (null, final custom?)) {
      // Через UTC: в дне перехода на летнее время не 24 часа.
      DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
      return (
        DateUtils.dateOnly(custom.start),
        day(custom.end).difference(day(custom.start)).inDays + 1,
      );
    }
    final days = (_period ?? ReportPeriod.week).days;
    final today = DateUtils.dateOnly(DateTime.now());
    return (today.subtract(Duration(days: days - 1)), days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (from, days) = _range;
    final period = _period;
    final stats = period == null
        ? ref.watch(rangeStatsProvider(from, days)).value
        : ref.watch(reportStatsProvider(period)).value;
    final leaders = period == null
        ? ref.watch(rangeLeadersProvider(from, days)).value
        : ref.watch(reportLeadersProvider(period)).value;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        actions: [
          IconButton(
            tooltip: l10n.reportsShare,
            icon: const Icon(OrdoIcons.iosShare, color: OrdoColors.primary),
            onPressed: stats == null
                ? null
                : () => shareReportText(l10n, _title(l10n), stats, leaders),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          0,
          OrdoSpacing.lg,
          OrdoSpacing.xxl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(l10n.reportsTitle, style: OrdoTypography.largeTitle),
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoSegmentedControl<ReportPeriod?>(
            segments: [
              OrdoSegment(value: ReportPeriod.day, label: l10n.reportsDay),
              OrdoSegment(value: ReportPeriod.week, label: l10n.reportsWeek),
              OrdoSegment(value: ReportPeriod.month, label: l10n.reportsMonth),
              OrdoSegment(value: null, label: l10n.reportsCustom),
            ],
            selected: _period,
            onChanged: _select,
          ),
          const SizedBox(height: OrdoSpacing.md),
          if (stats != null)
            ReportSummary(stats: stats, from: from, period: period),
          if (leaders != null) ...[
            const SizedBox(height: OrdoSpacing.md),
            ReportLeadersCard(
              // Свой период подписывает отмены как месяц: формулировка «за
              // период» одна на все длины.
              leaders: leaders,
              period: period ?? ReportPeriod.month,
            ),
          ],
          const SizedBox(height: OrdoSpacing.md),
          ReportExport(
            from: from,
            days: days,
            period: _period,
            title: _title(l10n),
            stats: stats,
            leaders: leaders,
          ),
        ],
      ),
    );
  }

  String _title(AppLocalizations l10n) {
    if ((_period, _custom) case (null, final custom?)) {
      final format = DateFormat('d MMM', 'ru');
      return '${format.format(custom.start)} – ${format.format(custom.end)}';
    }
    return reportPeriodName(l10n, _period);
  }
}
