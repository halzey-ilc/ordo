import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/product_stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Вариант: цена, сколько и где лежит, остальное мелко. Выбранный обведён.
class VariantCard extends StatelessWidget {
  const new({
    required this.variant,
    required this.fields,
    required this.stock,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final ProductVariant variant;
  final List<CustomField> fields;
  final ProductStock stock;
  final bool selected;

  /// `null` — выбирать не из чего.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final qty = stock.qtyOf(variant.id);
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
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
    return Semantics(
      selected: selected,
      child: Pressable(
        onPressed: onTap,
        child: Container(
          padding: const EdgeInsets.all(OrdoSpacing.lg),
          decoration: BoxDecoration(
            color: OrdoColors.surface,
            borderRadius: OrdoRadii.mdAll,
            border: Border.all(
              color: selected ? OrdoColors.primary : OrdoColors.surface,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: OrdoSpacing.xs,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      variant.name.isEmpty
                          ? l10n.catalogBaseVariant
                          : variant.name,
                      style: OrdoTypography.head,
                    ),
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  Text(variant.salePrice.format(), style: OrdoTypography.head),
                ],
              ),
              Text(
                qty == 0
                    ? l10n.goodsOutOfStock
                    : [
                        for (final (place, count)
                            in stock.places[variant.id] ?? const [])
                          '$place: $count',
                      ].join(' · '),
                style: OrdoTypography.footnote.copyWith(
                  color: qty == 0 ? OrdoColors.danger : OrdoColors.success,
                ),
              ),
              for (final (label, value) in details)
                Row(
                  children: [
                    Expanded(child: Text(label, style: muted)),
                    Text(value, style: OrdoTypography.footnote),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _format(AppLocalizations l10n, Object value) => switch (value) {
    true => l10n.commonYes,
    false => l10n.commonNo,
    _ => '$value',
  };
}

/// Телефон на складе: вариант, хвост IMEI, точка и сколько дней лежит.
class ModelUnitRow extends StatelessWidget {
  const new({
    required this.unit,
    required this.variant,
    required this.onTap,
    super.key,
  });

  final ModelUnit unit;
  final ProductVariant? variant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = DateTime.now().toUtc().difference(unit.receivedAt).inDays;
    final name = variant?.name ?? '';
    final imei = unit.imei;
    return OrdoRow(
      leading: PhoneArt.named(name, height: 44),
      title: imei == null || imei.length < 4
          ? l10n.productPhoneNoImei
          : l10n.productPhoneTail(imei.substring(imei.length - 4)),
      subtitle: [
        if (name.isNotEmpty) name,
        if (unit.isUsed) l10n.conditionUsed,
        if (unit.batteryPct case final pct?) l10n.cashierBattery(pct),
        unit.place,
        l10n.goodsDaysOnShelf(days),
      ].join(' · '),
      onTap: onTap,
    );
  }
}
