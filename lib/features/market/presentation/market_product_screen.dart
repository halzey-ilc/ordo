import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/variant_parts.dart';
import 'package:ordo/features/market/presentation/mall_map_screen.dart';
import 'package:ordo/features/market/presentation/market_contact_sheet.dart';
import 'package:ordo/features/market/presentation/market_photos.dart';
import 'package:ordo/features/market/presentation/market_product_parts.dart';
import 'package:ordo/features/market/presentation/market_shop_screen.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/features/market/presentation/torg_screens.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Товар и магазины (F-12): диапазон цен, магазины по порядку, бронь у
/// выбранного.
class MarketProductScreen extends ConsumerStatefulWidget {
  const new({required this.product, super.key});

  final MarketProduct product;

  @override
  ConsumerState<MarketProductScreen> createState() =>
      _MarketProductScreenState();
}

class _MarketProductScreenState extends ConsumerState<MarketProductScreen> {
  MarketSort _sort = MarketSort.cheaper;

  /// Выбранное предложение; по умолчанию самое дешёвое.
  late MarketOffer _selected = widget.product.best;
  late MarketProduct _product = widget.product;
  var _busy = false;

  Future<void> _book() async {
    if (!await requireAccount(context, ref, AccountReason.book)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .placeOrder(_selected);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        ref.invalidate(myOrdersProvider);
        final l10n = AppLocalizations.of(context);
        await showOrdoCelebration(
          context,
          title: l10n.orderDoneTitle,
          amount: value.total.format(),
          item: [value.title, value.shopName].join(' · '),
          note: l10n.orderDoneNote,
          action: l10n.dealNext,
        );
        if (!mounted) return;
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => OrderScreen(order: value)),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  Future<void> _contact() async {
    if (!await requireAccount(context, ref, AccountReason.chat)) return;
    if (mounted) await showMarketContact(context, _selected);
  }

  void _switchTo(MarketProduct product) => setState(() {
    _product = product;
    _selected = product.best;
  });

  /// Фото уехало вверх, под строкой состояния идёт текст.
  final ValueNotifier<bool> _covered = ValueNotifier(false);

  @override
  void dispose() {
    _covered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final product = _product;
    final best = product.best;
    // Другая память и цвет той же модели: переключаются на месте.
    final variants = [
      for (final p in MarketProduct.group(
        ref.watch(marketSearchProvider(best.productName)).value ?? const [],
      ))
        if (p.best.productName == best.productName) p,
    ];
    // Память и цвет описывают все варианты только вместе: есть хоть один
    // без цвета или с одной памятью на всех — показываем их чипами.
    final byStorage =
        StoragePicker.storages(variants).length > 1 &&
        variants.every((v) => storageOf(v.best.variantName) != null);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) {
          if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
            _covered.value = n.metrics.pixels > 220;
          }
          return false;
        },
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                MarketGallery(
                  product: product,
                  overlay: FinishPicker(
                    variants: variants,
                    current: product,
                    onSelected: _switchTo,
                  ),
                ),
                // Карточка заходит на фото скруглённым краем, как лист.
                Transform.translate(
                  offset: const Offset(0, -OrdoRadii.xl / 2),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: OrdoColors.background,
                      borderRadius: OrdoRadii.sheetTop,
                    ),
                    padding: const EdgeInsets.all(OrdoSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    best.productName,
                                    style: OrdoTypography.title1,
                                  ),
                                  Text(
                                    [
                                      if (best.variantName.isNotEmpty)
                                        best.variantName,
                                      if (product.warrantyMonths case final m?
                                          when m > 0)
                                        l10n.marketWarranty(m),
                                    ].join(' · '),
                                    style: OrdoTypography.subhead.copyWith(
                                      color: OrdoColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (byStorage)
                              StoragePicker(
                                variants: variants,
                                current: product,
                                onSelected: _switchTo,
                              ),
                          ],
                        ),
                        if (variants.length > 1 && !byStorage)
                          Padding(
                            padding: const EdgeInsets.only(top: OrdoSpacing.md),
                            child: Wrap(
                              spacing: OrdoSpacing.sm,
                              runSpacing: OrdoSpacing.sm,
                              children: [
                                for (final v in variants)
                                  OrdoChip(
                                    label: v.best.variantName,
                                    selected: v.best.groupKey == best.groupKey,
                                    onSelected: (_) => _switchTo(v),
                                  ),
                              ],
                            ),
                          ),
                        const SizedBox(height: OrdoSpacing.md),
                        BestPriceCard(product: product),
                        const SizedBox(height: OrdoSpacing.md),
                        OrdoCard(
                          child: Column(
                            children: [
                              MallPreview(
                                offers: product.offers,
                                selected: _selected,
                                onOpen: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => MallMapScreen(
                                      locationId: _selected.locationId,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: OrdoSpacing.md),
                              SellerRow(offer: _selected, onContact: _contact),
                            ],
                          ),
                        ),
                        OrdoSectionHeader(l10n.marketShopsCount(product.shops)),
                        if (product.offers.length > 1) ...[
                          OrdoSegmentedControl<MarketSort>(
                            segments: [
                              OrdoSegment(
                                value: MarketSort.cheaper,
                                label: l10n.marketSortCheaper,
                              ),
                              OrdoSegment(
                                value: MarketSort.inStock,
                                label: l10n.marketSortInStock,
                              ),
                            ],
                            selected: _sort,
                            onChanged: (sort) => setState(() => _sort = sort),
                          ),
                          const SizedBox(height: OrdoSpacing.md),
                        ],
                        OrdoGroup(
                          margin: EdgeInsets.zero,
                          children: [
                            for (final offer in product.sorted(_sort))
                              OfferRow(
                                offer: offer,
                                best:
                                    identical(offer, best) &&
                                    product.offers.length > 1,
                                selected: identical(offer, _selected),
                                onTap: () => setState(() => _selected = offer),
                              ),
                          ],
                        ),
                        const SizedBox(height: OrdoSpacing.md),
                        Pressable(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MarketShopScreen(
                                orgId: _selected.orgId,
                                name: _selected.shopName,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: OrdoSpacing.md,
                            ),
                            child: Text(
                              l10n.marketAboutShop(_selected.shopName),
                              style: OrdoTypography.label.copyWith(
                                color: OrdoColors.primary,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          l10n.marketLiveHint,
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Текст не должен проезжать под часами и значками связи.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: IgnorePointer(
                child: ValueListenableBuilder(
                  valueListenable: _covered,
                  builder: (context, covered, _) => AnimatedOpacity(
                    opacity: covered ? 1 : 0,
                    duration: OrdoMotion.of(context, OrdoMotion.fast),
                    child: const ColoredBox(color: OrdoColors.background),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.screen,
            OrdoSpacing.sm,
            OrdoSpacing.screen,
            OrdoSpacing.lg,
          ),
          child: Row(
            spacing: OrdoSpacing.sm,
            children: [
              Pressable(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TorgScreen(
                      // Запятая отделяет модель от бюджета в разборе фразы.
                      initialText: '${best.productName} ${best.variantName}'
                          .replaceAll(RegExp('[,.;·]'), ' ')
                          .replaceAll(RegExp(r'\s+'), ' ')
                          .trim(),
                    ),
                  ),
                ),
                child: Container(
                  height: OrdoSizes.control,
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: OrdoColors.torgBackground,
                    borderRadius: OrdoRadii.pillAll,
                    border: Border.all(
                      color: OrdoColors.torgSignal.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    spacing: OrdoSpacing.xs,
                    children: [
                      const Icon(
                        OrdoIcons.showChart,
                        size: 20,
                        color: OrdoColors.torgSignal,
                      ),
                      Text(
                        l10n.marketTorgShort,
                        style: OrdoTypography.label.copyWith(
                          color: OrdoColors.torgSignal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: OrdoButton(
                  shine: true,
                  label: l10n.marketBookShort(_selected.price.format()),
                  loading: _busy,
                  onPressed: _book,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
