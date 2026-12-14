import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/reports_screen.dart';
import 'package:ordo/features/spreadsheet/spreadsheet.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

final _log = Logger('reports');

/// Итоги периода словами: для Telegram, WhatsApp и почты.
String reportText(
  AppLocalizations l10n,
  String title,
  SalesStats stats,
  SalesLeaders? leaders,
) {
  final best = leaders?.products.firstOrNull;
  return [
    l10n.reportsShareText(title, stats.revenue.format(), stats.checks),
    if (stats.profit case final p?) l10n.reportsShareProfit(p.format()),
    if (best != null) l10n.reportsShareTop(best.name, best.qty),
  ].join('\n');
}

Future<void> shareReportText(
  AppLocalizations l10n,
  String title,
  SalesStats stats,
  SalesLeaders? leaders,
) => SharePlus.instance.share(
  ShareParams(text: reportText(l10n, title, stats, leaders)),
);

enum _Job { excel, pdf }

/// «Выгрузить неделю»: Excel на четыре листа, PDF на печать и итоги в
/// Telegram. Под ними — сколько записей в базе и всё ли уже в облаке.
class ReportExport extends ConsumerStatefulWidget {
  const new({
    required this.from,
    required this.days,
    required this.period,
    required this.title,
    required this.stats,
    required this.leaders,
    super.key,
  });

  final DateTime from;
  final int days;
  final ReportPeriod? period;
  final String title;
  final SalesStats? stats;
  final SalesLeaders? leaders;

  @override
  ConsumerState<ReportExport> createState() => _ReportExportState();
}

class _ReportExportState extends ConsumerState<ReportExport> {
  _Job? _job;

  /// Те же цифры, что на экране: товары, продавцы, оплата.
  List<ReportTable> _tables(AppLocalizations l10n) {
    final leaders = widget.leaders ?? const SalesLeaders();
    return [
      (
        title: l10n.reportsTabProducts,
        header: [l10n.reportsColName, l10n.reportsColQty, l10n.reportsColSum],
        rows: [
          for (final p in leaders.products) [p.name, p.qty, p.revenue],
        ],
      ),
      (
        title: l10n.reportsTabSellers,
        header: [
          l10n.reportsColName,
          l10n.reportsColChecks,
          l10n.reportsColRefunds,
          l10n.reportsColSum,
        ],
        rows: [
          for (final s in leaders.sellers)
            [s.name ?? l10n.reportsNoName, s.checks, s.refunds, s.revenue],
        ],
      ),
      (
        title: l10n.reportsTabPayments,
        header: [l10n.reportsColName, l10n.reportsColSum],
        rows: [
          for (final e in leaders.payments.entries)
            [paymentLabel(l10n, e.key), e.value],
        ],
      ),
    ];
  }

  Future<void> _run(_Job job, SalesStats stats) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _job = job);
    try {
      final tables = _tables(l10n);
      await switch (job) {
        _Job.excel => shareSalesWorkbook(
          ref,
          from: widget.from,
          to: widget.from.add(Duration(days: widget.days)),
          tables: tables,
        ),
        _Job.pdf => shareReportPdf(
          title: '${l10n.reportsTitle} · ${widget.title}',
          summary: [
            (l10n.reportsRevenue, stats.revenue.format()),
            if (stats.profit case final p?) (l10n.homeProfit, p.format()),
            (l10n.homeChecks, '${stats.checks}'),
          ],
          tables: tables,
        ),
      };
    } on Object catch (e, s) {
      _log.warning('Выгрузка отчёта: $job', e, s);
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportsExportFailed)));
    } finally {
      if (mounted) setState(() => _job = null);
    }
  }

  Future<void> _telegram(SalesStats stats) async {
    final l10n = AppLocalizations.of(context);
    final text = reportText(l10n, widget.title, stats, widget.leaders);
    try {
      if (await openTelegramText(text)) return;
    } on Object catch (e) {
      // Telegram не установлен: отдаём текст через обычное «Поделиться».
      _log.fine('Telegram не открылся', e);
    }
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = widget.stats;
    final busy = _job != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrdoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const OrdoIconTile(
                    OrdoIcons.tableChartOutlined,
                    color: OrdoColors.success,
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(switch (widget.period) {
                          ReportPeriod.day => l10n.reportsExportDay,
                          ReportPeriod.week => l10n.reportsExportWeek,
                          ReportPeriod.month => l10n.reportsExportMonth,
                          null => l10n.reportsExportTitle,
                        }, style: OrdoTypography.head),
                        Text(
                          l10n.reportsExportSheets,
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OrdoSpacing.md),
              Row(
                spacing: OrdoSpacing.sm,
                children: [
                  Expanded(
                    child: OrdoButton.small(
                      label: l10n.reportsExcel,
                      variant: OrdoButtonVariant.primary,
                      loading: _job == _Job.excel,
                      onPressed: stats == null || busy
                          ? null
                          : () => _run(_Job.excel, stats),
                    ),
                  ),
                  Expanded(
                    child: OrdoButton.small(
                      label: l10n.reportsPdf,
                      loading: _job == _Job.pdf,
                      onPressed: stats == null || busy
                          ? null
                          : () => _run(_Job.pdf, stats),
                    ),
                  ),
                  Expanded(
                    child: OrdoButton.small(
                      label: l10n.reportsTelegram,
                      icon: OrdoIcons.telegram,
                      onPressed: stats == null
                          ? null
                          : () => unawaited(_telegram(stats)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const _Base(),
      ],
    );
  }
}

class _Base extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final size = ref.watch(databaseSizeProvider).value;
    final sync = ref.watch(syncStateProvider).value;
    if (size == null || sync == null) return const SizedBox.shrink();
    final count = NumberFormat.decimalPattern('ru').format(size);
    return Padding(
      padding: const EdgeInsets.only(top: OrdoSpacing.md),
      child: Text(
        sync.hasPendingUploads
            ? l10n.reportsBaseWaiting(count, sync.pendingUploads)
            : l10n.reportsBase(count),
        textAlign: TextAlign.center,
        style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
      ),
    );
  }
}
