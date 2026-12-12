import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/data/catalog_providers.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/product_stock.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/catalog/presentation/product_hero.dart';
import 'package:ordo/features/catalog/presentation/product_parts.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Карточка модели: витрина, остатки по точкам, варианты и телефоны.
class ProductScreen extends ConsumerStatefulWidget {
  const new({
    required this.productId,
    required this.onEdit,
    required this.onClosed,
    required this.onOpenUnit,
    required this.onSell,
    super.key,
  });

  final String productId;
  final VoidCallback onEdit;

  /// Товар убран в архив: экран нужно закрыть.
  final VoidCallback onClosed;

  /// Открыть карточку телефона: продают именно его, по IMEI.
  final ValueChanged<String> onOpenUnit;

  /// Положить вариант без IMEI в чек.
  final ValueChanged<String> onSell;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  /// Выбранный вариант. Пока не выбирали — первый, что есть в наличии.
  String? _selected;

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.catalogArchiveTitle),
        content: Text(l10n.catalogArchiveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.catalogArchive),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref
        .read(catalogActionsProvider.notifier)
        .archive(widget.productId);
    if (result.isOk) widget.onClosed();
  }

  /// Снимок сразу появляется в карточке, на сервер уходит из очереди.
  Future<void> _changePhoto(ProductDetails product) async {
    final bytes = await pickPhotoBytes(context);
    if (bytes == null) return;
    final path = await ref
        .read(photoStoreProvider)
        .add(
          orgId: product.orgId,
          productId: product.id,
          bytes: Uint8List.fromList(bytes),
        );
    await ref.read(catalogRepositoryProvider).setPhoto(product.id, path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.productId;
    final product = ref.watch(productDetailsProvider(id)).value;
    if (product == null) {
      return const Scaffold(backgroundColor: OrdoColors.background);
    }
    final canEdit = ref.watch(canEditCatalogProvider).value ?? false;
    final fields = ref.watch(variantFieldsProvider).value ?? const [];
    final stock =
        ref.watch(productStockProvider(id)).value ?? const ProductStock();
    final serial = product.tracking == ProductTracking.serial;
    final byId = {for (final v in product.variants) v.id: v};
    final inStock = product.variants.where((v) => stock.qtyOf(v.id) > 0);
    final chosen = serial ? null : byId[_selected] ?? inStock.firstOrNull;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: OrdoColors.background,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            ProductHero(
              product: product,
              onPhoto: canEdit ? () => _changePhoto(product) : null,
              onEdit: canEdit ? widget.onEdit : null,
              onArchive: canEdit ? _archive : null,
            ),
            // Лист заходит на тёмную витрину скруглёнными углами.
            ColoredBox(
              color: OrdoColors.graphite,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: OrdoColors.background,
                  borderRadius: OrdoRadii.sheetTop,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Title(product: product, total: stock.total),
                    OrdoSectionHeader(l10n.productVariants),
                    for (final variant in product.variants)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          OrdoSpacing.lg,
                          0,
                          OrdoSpacing.lg,
                          OrdoSpacing.sm,
                        ),
                        child: VariantCard(
                          variant: variant,
                          fields: fields,
                          stock: stock,
                          selected:
                              chosen == variant && product.variants.length > 1,
                          onTap: serial
                              ? null
                              : () => setState(() => _selected = variant.id),
                        ),
                      ),
                    if (stock.units.isNotEmpty) ...[
                      OrdoSectionHeader(l10n.productPhones(stock.units.length)),
                      OrdoGroup(
                        children: [
                          for (final unit in stock.units)
                            ModelUnitRow(
                              unit: unit,
                              variant: byId[unit.variantId],
                              onTap: () => widget.onOpenUnit(unit.id),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: OrdoSpacing.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: chosen == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(OrdoSpacing.screen),
                  child: OrdoButton(
                    label: l10n.productSell(chosen.salePrice.format()),
                    onPressed: stock.qtyOf(chosen.id) > 0
                        ? () => widget.onSell(chosen.id)
                        : null,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Название, бренд с категорией и сколько всего на складе.
class _Title extends StatelessWidget {
  const new({required this.product, required this.total});

  final ProductDetails product;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.lg,
        OrdoSpacing.lg,
        OrdoSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(product.name, style: OrdoTypography.title1),
          ),
          const SizedBox(height: OrdoSpacing.xxs),
          Text(
            [
              ?product.brand,
              ?product.category?.name,
              switch (product.tracking) {
                ProductTracking.serial => l10n.catalogTrackingSerial,
                ProductTracking.quantity => l10n.catalogTrackingQuantity,
              },
            ].join(' · '),
            style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoBadge(
            total == 0 ? l10n.goodsOutOfStock : l10n.productOnHand(total),
            tone: total == 0 ? OrdoBadgeTone.danger : OrdoBadgeTone.success,
          ),
        ],
      ),
    );
  }
}
