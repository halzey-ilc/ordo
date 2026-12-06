import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/audit/audit.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/spreadsheet/spreadsheet.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Ещё»: точка продаж, команда, синхронизация, выход.
class MoreScreen extends ConsumerWidget {
  const new({
    required this.teamPath,
    required this.shopMarketPath,
    required this.marketPath,
    this.showcasePath,
    super.key,
  });

  final String teamPath;
  final String shopMarketPath;
  final String marketPath;
  final String? showcasePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locations = ref.watch(workLocationsProvider).value ?? const [];
    final current = ref.watch(currentLocationProvider);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        titleSpacing: OrdoSpacing.screen,
        title: Text(l10n.navMore, style: OrdoTypography.title),
        actions: const [SignOutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          Text(l10n.moreSync, style: OrdoTypography.subtitle),
          const SizedBox(height: OrdoSpacing.xs),
          const SyncStatusBar(),
          const SizedBox(height: OrdoSpacing.lg),
          if (locations.length > 1) ...[
            Text(l10n.moreLocation, style: OrdoTypography.subtitle),
            const SizedBox(height: OrdoSpacing.xs),
            Wrap(
              spacing: OrdoSpacing.xs,
              runSpacing: OrdoSpacing.xs,
              children: [
                for (final location in locations)
                  OrdoChip(
                    label: location.name,
                    selected: location.id == current?.id,
                    onSelected: (_) => ref
                        .read(currentLocationProvider.notifier)
                        .select(location),
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.lg),
          ],
          OrdoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: Text(l10n.moreTeam, style: OrdoTypography.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(teamPath),
                ),
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(l10n.opsTitle, style: OrdoTypography.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StockOpsScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(l10n.excelTitle, style: OrdoTypography.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SpreadsheetScreen(),
                    ),
                  ),
                ),
                if (ref.watch(isManagerProvider).value ?? false)
                  ListTile(
                    leading: const Icon(Icons.history_outlined),
                    title: Text(l10n.auditTitle, style: OrdoTypography.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuditScreen(),
                      ),
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(l10n.expensesTitle, style: OrdoTypography.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ExpensesScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(
                    l10n.shopMarketTitle,
                    style: OrdoTypography.label,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(shopMarketPath),
                ),
                ListTile(
                  leading: const Icon(Icons.shopping_bag_outlined),
                  title: Text(l10n.moreMarket, style: OrdoTypography.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(marketPath),
                ),
                if (showcasePath case final path?)
                  ListTile(
                    leading: const Icon(Icons.widgets_outlined),
                    title: Text(
                      l10n.catalogOpenShowcase,
                      style: OrdoTypography.label,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(path),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
