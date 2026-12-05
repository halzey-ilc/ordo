import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Карточка товара: варианты, цены, кастомные поля.
class ProductScreen extends ConsumerWidget {
  const new({
    required this.productId,
    required this.onEdit,
    required this.onClosed,
    super.key,
  });

  final String productId;
  final VoidCallback onEdit;

  /// Товар убран в архив: экран нужно закрыть.
  final VoidCallback onClosed;

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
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
        .archive(productId);
    if (result.isOk) onClosed();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final product = ref.watch(productDetailsProvider(productId)).value;
    final canEdit = ref.watch(canEditCatalogProvider).value ?? false;
    final fields = ref.watch(variantFieldsProvider).value ?? const [];
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        actions: [
          if (canEdit && product != null) ...[
            IconButton(
              tooltip: l10n.catalogEdit,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l10n.catalogArchive,
              onPressed: () => _archive(context, ref),
              icon: const Icon(Icons.archive_outlined),
            ),
          ],
        ],
      ),
      body: product == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              children: [
                Text(product.name, style: OrdoTypography.headline),
                const SizedBox(height: OrdoSpacing.xs),
                Text(
                  [
                    ?product.brand,
                    ?product.category?.name,
                    switch (product.tracking) {
                      ProductTracking.serial => l10n.catalogTrackingSerial,
                      ProductTracking.quantity => l10n.catalogTrackingQuantity,
                    },
                  ].join(' · '),
                  style: OrdoTypography.bodySmall.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.lg),
                for (final variant in product.variants) ...[
                  _VariantCard(variant: variant, fields: fields),
                  const SizedBox(height: OrdoSpacing.sm),
                ],
              ],
            ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const new({required this.variant, required this.fields});

  final ProductVariant variant;
  final List<CustomField> fields;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = <(String, String)>[
      if (variant.minPrice != variant.salePrice)
        (l10n.catalogMinPrice, variant.minPrice.format()),
      if (variant.warrantyMonths case final months?)
        (l10n.catalogWarranty, l10n.catalogWarrantyMonths(months)),
      if (variant.barcode case final barcode?) (l10n.catalogBarcode, barcode),
      if (variant.sku case final sku?) (l10n.catalogSku, sku),
      for (final field in fields)
        if (variant.attributes[field.key] case final value?)
          (field.label, _format(l10n, value)),
    ];
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  variant.name.isEmpty ? l10n.catalogBaseVariant : variant.name,
                  style: OrdoTypography.subtitle,
                ),
              ),
              Text(
                variant.salePrice.format(),
                style: OrdoTypography.amountSmall,
              ),
            ],
          ),
          for (final (label, value) in details) ...[
            const SizedBox(height: OrdoSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: OrdoTypography.bodySmall.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
                Text(value, style: OrdoTypography.bodySmall),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _format(AppLocalizations l10n, Object value) => switch (value) {
    true => l10n.commonYes,
    false => l10n.commonNo,
    _ => '$value',
  };
}
