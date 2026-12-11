import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/reports_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Что продаётся»: товары периода по выручке (F-09).
class ReportTopProducts extends StatelessWidget {
  const new({required this.products, super.key});

  final List<TopProduct> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoGroup(
      // Отчёт уже внутри отступов экрана.
      margin: EdgeInsets.zero,
      children: [
        for (final product in products)
          OrdoRow(
            title: product.name.isEmpty
                ? l10n.reportsUnknownItem
                : product.name,
            subtitle: l10n.reportsQty(product.qty),
            trailing: Text(
              product.revenue.format(),
              style: OrdoTypography.callout,
            ),
          ),
      ],
    );
  }
}

/// «Продавцы»: выручка каждого и отмены, если были (F-09). Лидер с
/// шафрановым аватаром.
class ReportTopSellers extends StatelessWidget {
  const new({required this.sellers, required this.period, super.key});

  final List<TopSeller> sellers;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoGroup(
      margin: EdgeInsets.zero,
      children: [
        for (final (index, seller) in sellers.indexed)
          OrdoRow(
            leading: OrdoAvatar(
              seller.name ?? l10n.reportsNoName,
              accent: index == 0 && seller.revenue.amountMinor > 0,
            ),
            title: seller.name ?? l10n.reportsNoName,
            subtitle: seller.refunds == 0
                ? l10n.reportsChecks(seller.checks)
                : null,
            below: seller.refunds == 0
                ? null
                : Text(
                    _refundsText(l10n, seller.refunds),
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.danger,
                    ),
                  ),
            trailing: Text(
              seller.revenue.format(),
              style: OrdoTypography.callout,
            ),
          ),
      ],
    );
  }

  String _refundsText(AppLocalizations l10n, int count) => switch (period) {
    ReportPeriod.day => l10n.reportsRefundsDay(count),
    ReportPeriod.week => l10n.reportsRefundsWeek(count),
    ReportPeriod.month => l10n.reportsRefundsMonth(count),
  };
}
