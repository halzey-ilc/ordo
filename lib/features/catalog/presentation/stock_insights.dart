import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Что решить по складу сейчас: что кончается и что залежалось.
class StockInsights extends ConsumerWidget {
  const new({super.key});

  /// Карточек о нехватке: больше пяти никто не пролистает.
  static const _limit = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pace = ref.watch(stockPaceProvider).value;
    final products = ref.watch(catalogAllProvider).value ?? const [];
    final stale = ref.watch(stockFilterCountsProvider)[StockFilter.stale] ?? 0;
    final cards = [
      if (pace != null)
        for (final p in pace.runningOut(products).take(_limit))
          _RunsOutCard(product: p, pace: pace),
      if (stale > 0)
        _Card(
          label: l10n.goodsStaleTitle(CatalogProduct.staleDays),
          title: l10n.goodsStaleCount(stale),
          hint: l10n.goodsStaleHint,
          button: OrdoButton.small(
            label: l10n.goodsStaleOpen,
            onPressed: () => ref
                .read(catalogFilterStateProvider.notifier)
                .setStock(StockFilter.stale),
          ),
        ),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.lg,
        0,
        OrdoSpacing.lg,
        OrdoSpacing.sm,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OrdoSpacing.sm,
          children: cards,
        ),
      ),
    );
  }
}

class _RunsOutCard extends StatelessWidget {
  const new({required this.product, required this.pace});

  final CatalogProduct product;
  final StockPace pace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = pace.daysLeft(product) ?? 0;
    final order = pace.toOrder(product);
    return _Card(
      dark: true,
      label: days == 0 ? l10n.goodsRunsOutToday : l10n.goodsRunsOut(days),
      title: product.name,
      hint: switch (pace.perDay(product.id)) {
        0 => l10n.goodsPace(pace.sold[product.id] ?? 0, product.onHand),
        final perDay => l10n.goodsPacePerDay(perDay, product.onHand),
      },
      button: OrdoButton.small(
        label: l10n.goodsOrder(order),
        variant: OrdoButtonVariant.accent,
        // Отдельного модуля закупок нет: готовый текст уходит поставщику
        // туда, где с ним и так переписываются.
        onPressed: () => unawaited(
          SharePlus.instance.share(
            ShareParams(text: l10n.goodsOrderText(product.name, order)),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const new({
    required this.label,
    required this.title,
    required this.hint,
    required this.button,
    this.dark = false,
  });

  final String label;
  final String title;
  final String hint;
  final Widget button;

  /// Бирюзовая карточка: срочное.
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    width: 252,
    padding: const EdgeInsets.all(OrdoSpacing.lg),
    decoration: BoxDecoration(
      color: dark ? null : OrdoColors.surface,
      gradient: dark ? OrdoGradients.primary : null,
      borderRadius: OrdoRadii.lgAll,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.caption.copyWith(
            fontWeight: OrdoTypography.semibold,
            color: dark ? OrdoColors.assistantMint : OrdoColors.danger,
          ),
        ),
        const SizedBox(height: OrdoSpacing.xs),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.head.copyWith(
            color: dark ? OrdoColors.onGraphite : null,
          ),
        ),
        Text(
          hint,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.footnote.copyWith(
            color: dark ? OrdoColors.onPrimaryMuted : OrdoColors.muted,
          ),
        ),
        const Spacer(),
        const SizedBox(height: OrdoSpacing.sm),
        button,
      ],
    ),
  );
}
