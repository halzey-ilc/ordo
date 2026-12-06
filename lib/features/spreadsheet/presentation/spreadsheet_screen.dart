import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/spreadsheet/data/spreadsheet_providers.dart';
import 'package:ordo/features/spreadsheet/data/spreadsheet_service.dart';
import 'package:ordo/features/spreadsheet/domain/workbook.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void _toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

String _issue(AppLocalizations l10n, ImportIssue issue) => switch (issue) {
  ImportIssue.noProduct => l10n.excelIssueNoProduct,
  ImportIssue.badPrice => l10n.excelIssueBadPrice,
  ImportIssue.badQty => l10n.excelIssueBadQty,
  ImportIssue.badImei => l10n.excelIssueBadImei,
  ImportIssue.duplicateImei => l10n.excelIssueDuplicateImei,
  ImportIssue.newVariantOfExisting => l10n.excelIssueNewVariant,
};

String _stamp() {
  final n = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${n.year}-${two(n.month)}-${two(n.day)}';
}

/// Отдаёт файл в WhatsApp, Telegram, почту или «Файлы».
Future<void> _share(List<int> bytes, String name) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile(
          file.path,
          mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ),
      ],
    ),
  );
}

/// «Excel»: выгрузка остатков и продаж, загрузка товаров и прихода.
class SpreadsheetScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SpreadsheetScreen> createState() => _SpreadsheetScreenState();
}

class _SpreadsheetScreenState extends ConsumerState<SpreadsheetScreen> {
  bool _busy = false;
  bool _allLocations = false;

  /// Долгие действия блокируют кнопки и показывают индикатор. Сборка и
  /// разбор .xlsx идут в отдельном isolate: интерфейс не замирает.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? get _locationId =>
      _allLocations ? null : ref.read(currentLocationProvider)?.id;

  Future<void> _exportStock() => _run(() async {
    final withCost = await ref.read(seesCostsProvider.future);
    final rows = await ref
        .read(spreadsheetServiceProvider)
        .stockRows(withCost: withCost, locationId: _locationId);
    final bytes = await Isolate.run(
      () => encodeStock(rows, withCost: withCost),
    );
    await _share(bytes, 'ordo-ostatki-${_stamp()}.xlsx');
  });

  Future<void> _exportSales() => _run(() async {
    final now = DateTime.now();
    final rows = await ref
        .read(spreadsheetServiceProvider)
        .saleRows(
          DateTime(now.year, now.month, now.day - 29),
          locationId: _locationId,
        );
    final bytes = await Isolate.run(() => encodeSales(rows));
    await _share(bytes, 'ordo-prodazhi-${_stamp()}.xlsx');
  });

  Future<void> _template() => _run(() async {
    final withCost = await ref.read(seesCostsProvider.future);
    final bytes = await Isolate.run(
      () => encodeStock(const [], withCost: withCost),
    );
    await _share(bytes, 'ordo-shablon.xlsx');
  });

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );
    if (files.isEmpty || !mounted) return;
    ImportPlan? plan;
    await _run(() async {
      final bytes = await files.first.readAsBytes();
      final parsed = await Isolate.run(() => parseImport(bytes));
      if (!mounted) return;
      switch (parsed) {
        case (sheet: final sheet?, error: _):
          plan = await ref.read(spreadsheetServiceProvider).plan(sheet);
        case (sheet: _, error: ImportFormatError.notXlsx):
          _toast(context, l10n.excelNotXlsx);
        case _:
          _toast(context, l10n.excelNoProductColumn);
      }
    });
    final ready = plan;
    if (ready == null || !mounted) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PreviewSheet(plan: ready),
    );
    if (confirmed != true || !mounted) return;
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    await _run(() async {
      final result = await ref
          .read(spreadsheetServiceProvider)
          .apply(ready, location);
      if (!mounted) return;
      switch (result) {
        case Ok(:final value) when value.receiptFailure != null:
          _toast(context, l10n.excelReceiptFailed);
        case Ok(:final value):
          _toast(context, l10n.excelDone(value.products, value.received));
        case Err(failure: CatalogNotAllowed()):
          _toast(context, l10n.excelNoCatalogRights);
        case Err(:final failure):
          _toast(context, failure.debugMessage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locations = ref.watch(workLocationsProvider).value ?? const [];
    final current = ref.watch(currentLocationProvider);
    Widget tile(IconData icon, String title, String hint, VoidCallback onTap) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title, style: OrdoTypography.label),
          subtitle: Text(hint),
          trailing: const Icon(Icons.chevron_right),
          enabled: !_busy,
          onTap: onTap,
        );

    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.excelTitle, style: OrdoTypography.title),
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          if (locations.length > 1) ...[
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                if (current != null)
                  OrdoChip(
                    label: current.name,
                    selected: !_allLocations,
                    onSelected: (_) => setState(() => _allLocations = false),
                  ),
                OrdoChip(
                  label: l10n.excelAllLocations,
                  selected: _allLocations,
                  onSelected: (_) => setState(() => _allLocations = true),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
          ],
          Text(l10n.excelExport, style: OrdoTypography.subtitle),
          const SizedBox(height: OrdoSpacing.xs),
          OrdoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                tile(
                  Icons.inventory_2_outlined,
                  l10n.excelStock,
                  l10n.excelStockHint,
                  _exportStock,
                ),
                tile(
                  Icons.receipt_long_outlined,
                  l10n.excelSales,
                  l10n.excelSalesHint,
                  _exportSales,
                ),
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          Text(l10n.excelImport, style: OrdoTypography.subtitle),
          const SizedBox(height: OrdoSpacing.xs),
          OrdoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                tile(
                  Icons.upload_file_outlined,
                  l10n.excelPick,
                  l10n.excelPickHint,
                  _import,
                ),
                tile(
                  Icons.table_chart_outlined,
                  l10n.excelTemplate,
                  l10n.excelTemplateHint,
                  _template,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewSheet extends StatelessWidget {
  const new({required this.plan});

  final ImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.excelPreview, style: OrdoTypography.title),
              const SizedBox(height: OrdoSpacing.sm),
              Text(
                l10n.excelNewProducts(plan.newProducts),
                style: OrdoTypography.label,
              ),
              Text(l10n.excelMatched(plan.matched)),
              Text(
                l10n.excelIncoming(plan.incoming),
                style: OrdoTypography.label,
              ),
              if (plan.skippedImeis > 0)
                Text(l10n.excelSkipped(plan.skippedImeis)),
              if (plan.errors.isNotEmpty) ...[
                const SizedBox(height: OrdoSpacing.sm),
                Text(
                  l10n.excelErrorCount(plan.errors.length),
                  style: OrdoTypography.label.copyWith(
                    color: OrdoColors.danger,
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: plan.errors.length,
                    itemBuilder: (_, i) => Text(
                      l10n.excelErrorLine(
                        _issue(l10n, plan.errors[i].issue),
                        plan.errors[i].line,
                      ),
                      style: OrdoTypography.bodySmall,
                    ),
                  ),
                ),
              ],
              if (plan.isEmpty) ...[
                const SizedBox(height: OrdoSpacing.sm),
                Text(l10n.excelNothing),
              ],
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(
                label: l10n.excelApply,
                onPressed: plan.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
