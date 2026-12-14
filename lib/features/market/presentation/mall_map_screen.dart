import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/mall.dart';
import 'package:ordo/features/market/presentation/mall_scheme.dart';
import 'package:ordo/features/market/presentation/market_shop_screen.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/write_to_shop.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Белая капсула поиска без рамки, как на главной Маркета.
const _pill = OutlineInputBorder(
  borderRadius: OrdoRadii.pillAll,
  borderSide: BorderSide.none,
);

/// Где магазин: здание этажами, поиск по имени и номеру бутика, путь до
/// здания в картах телефона.
class MallMapScreen extends ConsumerStatefulWidget {
  const new({this.locationId, super.key});

  /// Точка, с которой открыли: её этаж и здание сразу на экране.
  final String? locationId;

  @override
  ConsumerState<MallMapScreen> createState() => _MallMapScreenState();
}

class _MallMapScreenState extends ConsumerState<MallMapScreen> {
  late String? _shopId = widget.locationId;
  String? _building;
  int? _floor;

  void _search(List<Mall> malls, String query) {
    if (query.trim().isEmpty) return;
    for (final mall in malls) {
      for (final shop in mall.shops) {
        if (shop.matches(query.trim())) return _select(mall, shop);
      }
    }
  }

  void _select(Mall mall, MallShop shop) => setState(() {
    _building = mall.name;
    _shopId = shop.locationId;
    _floor = shop.floor;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offers = ref.watch(marketSearchProvider(''));
    final malls = Mall.from([...?offers.value]);
    final mall =
        malls.where((m) => m.name == _building).firstOrNull ??
        malls
            .where((m) => m.shops.any((s) => s.locationId == _shopId))
            .firstOrNull ??
        malls.firstOrNull;
    final shop =
        mall?.shops.where((s) => s.locationId == _shopId).firstOrNull ??
        (_floor == null ? mall?.shops.firstOrNull : null);
    final floor = _floor ?? shop?.floor ?? 1;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              child: Row(
                children: [
                  OrdoCircleButton(
                    icon: OrdoIcons.chevronLeft,
                    semanticLabel: l10n.marketBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mall?.name ?? l10n.mallTitle,
                          style: OrdoTypography.title2,
                        ),
                        Text(
                          mall == null
                              ? l10n.mallSchemeNote
                              : l10n.mallSummary(
                                  mall.floors,
                                  mall.shops.length,
                                ),
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.screen,
              ),
              child: TextField(
                textInputAction: TextInputAction.search,
                onChanged: (q) => _search(malls, q),
                decoration: InputDecoration(
                  hintText: l10n.mallSearch,
                  prefixIcon: const Icon(
                    OrdoIcons.search,
                    color: OrdoColors.primary,
                  ),
                  fillColor: OrdoColors.surface,
                  filled: true,
                  border: _pill,
                  enabledBorder: _pill,
                ),
              ),
            ),
            if (malls.length > 1)
              SizedBox(
                height: OrdoSizes.control,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.screen,
                    vertical: OrdoSpacing.sm,
                  ),
                  children: [
                    for (final m in malls)
                      Padding(
                        padding: const EdgeInsets.only(right: OrdoSpacing.sm),
                        child: OrdoChip(
                          label: m.name,
                          selected: m.name == mall?.name,
                          onSelected: (_) => setState(() {
                            _building = m.name;
                            _shopId = m.shops.first.locationId;
                            _floor = m.shops.first.floor;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: switch (offers) {
                AsyncError(:final error) => MarketErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(marketSearchProvider('')),
                ),
                _ when mall != null => Stack(
                  children: [
                    Positioned.fill(
                      child: MallScheme(
                        mall: mall,
                        floor: floor,
                        selected: shop,
                        floorLabel: l10n.mallFloor,
                        onFloor: (f) => setState(() {
                          _floor = f;
                          _building = mall.name;
                          _shopId = mall.onFloor(f).firstOrNull?.locationId;
                        }),
                        onShop: (s) => _select(mall, s),
                      ),
                    ),
                    Positioned(
                      left: OrdoSpacing.screen,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Text(
                          l10n.mallTurnHint,
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ),
                    ),
                    if (mall.floors > 1)
                      Positioned(
                        right: OrdoSpacing.md,
                        top: OrdoSpacing.md,
                        child: _FloorPicker(
                          floors: mall.floors,
                          selected: floor,
                          label: l10n.mallFloor,
                          onSelected: (f) => setState(() {
                            _floor = f;
                            _building = mall.name;
                            _shopId = mall.onFloor(f).firstOrNull?.locationId;
                          }),
                        ),
                      ),
                  ],
                ),
                AsyncData() => Center(child: Text(l10n.mallEmpty)),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
            if (mall != null) _ShopCard(mall: mall, floor: floor, shop: shop),
          ],
        ),
      ),
    );
  }
}

class _FloorPicker extends StatelessWidget {
  const new({
    required this.floors,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final int floors;
  final int selected;
  final String Function(int floor) label;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(OrdoSpacing.xs),
    decoration: const BoxDecoration(
      color: OrdoColors.surface,
      borderRadius: OrdoRadii.xlAll,
      boxShadow: OrdoShadows.raised,
    ),
    child: Column(
      children: [
        for (var f = floors; f >= 1; f--)
          Semantics(
            button: true,
            selected: f == selected,
            label: label(f),
            child: GestureDetector(
              onTap: () => onSelected(f),
              child: AnimatedContainer(
                duration: OrdoMotion.of(context, OrdoMotion.fast),
                width: OrdoSizes.controlSmall,
                height: OrdoSizes.controlSmall,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: f == selected ? OrdoGradients.primary : null,
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Text(
                    '$f',
                    style: OrdoTypography.head.copyWith(
                      color: f == selected
                          ? OrdoColors.onGraphite
                          : OrdoColors.graphite,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Выбранный магазин: адрес, что есть, путь и чат.
class _ShopCard extends ConsumerWidget {
  const new({required this.mall, required this.floor, required this.shop});

  final Mall mall;
  final int floor;
  final MallShop? shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shop = this.shop;
    final hours = ref.watch(shopHoursProvider).value?[shop?.orgId];
    final open = hours?.isOpen(DateTime.now()) ?? true;
    final neighbours = mall.onFloor(floor).toList();
    final goods = {
      for (final s in neighbours)
        for (final o in s.offers) o.productName,
    }.take(3).join(', ');
    final muted = OrdoTypography.subhead.copyWith(color: OrdoColors.muted);
    return Container(
      margin: const EdgeInsets.all(OrdoSpacing.screen),
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
        boxShadow: OrdoShadows.raised,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shop == null)
            Text(l10n.mallFloorEmpty(l10n.mallFloor(floor)), style: muted)
          else ...[
            if (neighbours.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                child: Text(
                  [
                    l10n.mallFloor(floor),
                    l10n.mallFloorShops(goods, neighbours.length),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ),
            Pressable(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      MarketShopScreen(orgId: shop.orgId, name: shop.name),
                ),
              ),
              child: Row(
                children: [
                  ShopAvatar(name: shop.name),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shop.name, style: OrdoTypography.head),
                        Text(
                          [
                            if (shop.address.floor case final f?)
                              l10n.mallFloor(f),
                            if (shop.address.unit case final u?)
                              l10n.mallUnit(u),
                          ].join(' · '),
                          style: muted,
                        ),
                        Text(
                          [
                            if (hours != null && open)
                              l10n.mallOpenTill(hours.closes)
                            else if (hours != null)
                              l10n.mallClosedTill(hours.opens),
                            l10n.mallFrom(
                              shop.headline.productName,
                              shop.headline.price.format(),
                            ),
                          ].join(' · '),
                          style: OrdoTypography.footnote.copyWith(
                            color: open ? OrdoColors.success : OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: OrdoSpacing.md),
          Row(
            children: [
              Expanded(
                child: OrdoButton(
                  label: l10n.mallRoute,
                  onPressed: () => unawaited(
                    launchUrl(
                      Uri.https('www.google.com', '/maps/search/', {
                        'api': '1',
                        'query': '${mall.name}, Бишкек',
                      }),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ),
              if (shop != null) ...[
                const SizedBox(width: OrdoSpacing.sm),
                OrdoCircleButton(
                  icon: OrdoIcons.chatBubbleOutline,
                  semanticLabel: l10n.mallWrite(shop.name),
                  onPressed: () => unawaited(
                    writeToShop(
                      context,
                      ref,
                      orgId: shop.orgId,
                      shopName: shop.name,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
