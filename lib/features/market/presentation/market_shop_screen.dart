import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_cards.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/write_to_shop.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Магазин (F-15): где он, что есть сейчас.
class MarketShopScreen extends ConsumerWidget {
  const new({required this.orgId, required this.name, super.key});

  final String orgId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(shopShowcaseProvider(orgId));
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(OrdoIcons.chevronLeft),
                label: Text(l10n.marketBack),
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                ShopAvatar(name: name, highlight: true),
                const SizedBox(width: OrdoSpacing.md),
                Expanded(child: Text(name, style: OrdoTypography.title1)),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton(
              label: l10n.marketWrite,
              icon: OrdoIcons.chatBubbleOutline,
              variant: OrdoButtonVariant.tonal,
              onPressed: () =>
                  writeToShop(context, ref, orgId: orgId, shopName: name),
            ),
            ...switch (result) {
              AsyncData(:final value) => _content(l10n, value),
              AsyncError(:final error) => [
                MarketErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(shopShowcaseProvider(orgId)),
                ),
              ],
              _ => [
                const Padding(
                  padding: EdgeInsets.all(OrdoSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            },
            const SizedBox(height: OrdoSpacing.lg),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l10n, List<MarketOffer> offers) {
    final addresses = {
      for (final o in offers) o.locationAddress ?? o.locationName,
    };
    return [
      const SizedBox(height: OrdoSpacing.sm),
      for (final address in addresses)
        Padding(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.xxs),
          child: Row(
            children: [
              const Icon(
                OrdoIcons.placeOutlined,
                size: OrdoSpacing.lg,
                color: OrdoColors.muted,
              ),
              const SizedBox(width: OrdoSpacing.xs),
              Expanded(
                child: Text(
                  address,
                  style: OrdoTypography.subhead.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      OrdoSectionHeader(
        l10n.marketShopNow(offers.fold(0, (sum, o) => sum + o.qty)),
      ),
      MarketProductList(products: MarketProduct.group(offers)),
    ];
  }
}
