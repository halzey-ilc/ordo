import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/data/catalog_providers.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/catalog/presentation/category_dialog.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

part 'product_editor_screen_variants.dart';

/// Поля одного варианта в форме.
final class _VariantForm {
  new({ProductVariant? from})
    : id = from?.id,
      name = TextEditingController(text: from?.name),
      price = TextEditingController(
        text: from == null ? '' : '${from.salePrice.amountMinor ~/ 100}',
      ),
      minPrice = TextEditingController(
        text: from == null || from.minPrice == from.salePrice
            ? ''
            : '${from.minPrice.amountMinor ~/ 100}',
      ),
      barcode = TextEditingController(text: from?.barcode),
      sku = TextEditingController(text: from?.sku),
      warranty = TextEditingController(
        text: from?.warrantyMonths?.toString() ?? '',
      ),
      attributes = {...?from?.attributes};

  final String? id;
  final TextEditingController name;
  final TextEditingController price;
  final TextEditingController minPrice;
  final TextEditingController barcode;
  final TextEditingController sku;
  final TextEditingController warranty;

  /// Все значения, включая ключи без поля в форме: их не теряем.
  final Map<String, Object?> attributes;

  VariantInput toInput() => VariantInput(
    id: id,
    name: name.text,
    salePrice: price.text,
    minPrice: minPrice.text,
    barcode: barcode.text,
    sku: sku.text,
    warrantyMonths: warranty.text,
    attributes: attributes,
  );

  void dispose() {
    for (final c in [name, price, minPrice, barcode, sku, warranty]) {
      c.dispose();
    }
  }
}

/// Новый товар или правка: название, бренд, категория, варианты.
class ProductEditorScreen extends ConsumerStatefulWidget {
  const new({
    required this.onDone,
    this.productId,
    this.initialBarcode,
    super.key,
  });

  /// `null` — новый товар.
  final String? productId;

  /// Новый товар из прихода: код, который не нашёлся в каталоге.
  final String? initialBarcode;
  final VoidCallback onDone;

  @override
  ConsumerState<ProductEditorScreen> createState() =>
      _ProductEditorScreenState();
}

class _ProductEditorScreenState extends ConsumerState<ProductEditorScreen> {
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _variants = <_VariantForm>[];
  String? _categoryId;
  ProductTracking _tracking = .quantity;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.productId case final id?) {
      unawaited(_load(id));
    } else {
      final form = _VariantForm();
      _variants.add(form);
      _loaded = true;
      if (widget.initialBarcode case final code?) {
        form.barcode.text = code;
        unawaited(_fillFromBarcode(code));
      }
    }
  }

  /// Новый товар по штрихкоду: название, бренд и учёт из общей базы.
  /// Уже введённое не трогаем.
  Future<void> _fillFromBarcode(String code) async {
    if (widget.productId != null || _name.text.trim().isNotEmpty) return;
    final info = await ref.read(barcodeLookupProvider).find(code);
    if (info == null || !mounted || _name.text.trim().isNotEmpty) return;
    setState(() {
      _name.text = info.name;
      if (_brand.text.trim().isEmpty) _brand.text = info.brand ?? '';
      if (info.serial case final serial?) {
        _tracking = serial ? .serial : .quantity;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).catalogFoundInBase)),
    );
  }

  Future<void> _load(String id) async {
    final product = await ref
        .read(catalogRepositoryProvider)
        .watchProduct(id)
        .first;
    if (!mounted) return;
    setState(() {
      if (product != null) {
        _name.text = product.name;
        _brand.text = product.brand ?? '';
        _categoryId = product.category?.id;
        _tracking = product.tracking;
        _variants.addAll([
          for (final v in product.variants) _VariantForm(from: v),
        ]);
      }
      if (_variants.isEmpty) _variants.add(_VariantForm());
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    for (final v in _variants) {
      v.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await ref
        .read(productEditorViewModelProvider.notifier)
        .save(
          productId: widget.productId,
          name: _name.text,
          brand: _brand.text,
          categoryId: _categoryId,
          tracking: _tracking,
          variants: [for (final v in _variants) v.toInput()],
        );
    if (saved && mounted) widget.onDone();
  }

  String? _errorText(AppLocalizations l10n, CatalogFailure? error) =>
      switch (error) {
        null => null,
        ProductNameEmpty() => l10n.catalogErrorNameEmpty,
        ProductNameTooLong() => l10n.catalogErrorNameTooLong(
          ProductDraft.maxNameLength,
        ),
        ProductPriceInvalid() => l10n.catalogErrorPriceInvalid,
        MinPriceAboveSale() => l10n.catalogErrorMinPrice,
        WarrantyInvalid() => l10n.catalogErrorWarranty,
        NoVariants() || VariantNameEmpty() => l10n.catalogErrorVariantName,
        VariantNameDuplicate(:final name) => l10n.catalogErrorVariantDuplicate(
          name,
        ),
        CatalogNoOrganization() => l10n.catalogErrorNoOrganization,
        CatalogNotAllowed() => l10n.catalogErrorNotAllowed,
        CategoryNameInvalid() || ProductNotFound() => l10n.catalogErrorSave,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(productEditorViewModelProvider);
    final categories = ref.watch(catalogCategoriesProvider).value ?? const [];
    final fields = ref.watch(variantFieldsProvider).value ?? const [];
    final error = state.error;
    final nameError = error is ProductNameEmpty || error is ProductNameTooLong
        ? _errorText(l10n, error)
        : null;
    final generalError = nameError == null ? _errorText(l10n, error) : null;
    final isNew = widget.productId == null;

    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(isNew ? l10n.catalogAddProduct : l10n.catalogEdit),
      ),
      body: !_loaded
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              children: [
                OrdoTextField(
                  label: l10n.catalogProductName,
                  hint: l10n.catalogProductNameHint,
                  controller: _name,
                  errorText: nameError,
                  textInputAction: TextInputAction.next,
                  autofocus: isNew,
                ),
                const SizedBox(height: OrdoSpacing.md),
                OrdoTextField(
                  label: l10n.catalogBrand,
                  controller: _brand,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: OrdoSpacing.lg),
                Text(l10n.catalogCategory, style: OrdoTypography.label),
                const SizedBox(height: OrdoSpacing.sm),
                Wrap(
                  spacing: OrdoSpacing.sm,
                  runSpacing: OrdoSpacing.sm,
                  children: [
                    for (final category in categories)
                      OrdoChip(
                        label: category.name,
                        selected: _categoryId == category.id,
                        onSelected: (on) => setState(
                          () => _categoryId = on ? category.id : null,
                        ),
                      ),
                    OrdoChip(
                      label: l10n.catalogNewCategoryShort,
                      selected: false,
                      onSelected: (_) async {
                        final created = await showNewCategoryDialog(
                          context,
                          ref,
                        );
                        if (created != null && mounted) {
                          setState(() => _categoryId = created.id);
                        }
                      },
                    ),
                  ],
                ),
                if (isNew) ...[
                  const SizedBox(height: OrdoSpacing.lg),
                  OrdoSegmentedControl<ProductTracking>(
                    segments: [
                      OrdoSegment(
                        value: .quantity,
                        label: l10n.catalogTrackingQuantity,
                      ),
                      OrdoSegment(
                        value: .serial,
                        label: l10n.catalogTrackingSerial,
                      ),
                    ],
                    selected: _tracking,
                    onChanged: (value) => setState(() => _tracking = value),
                  ),
                ],
                const SizedBox(height: OrdoSpacing.xl),
                Text(l10n.catalogVariantsTitle, style: OrdoTypography.title),
                const SizedBox(height: OrdoSpacing.sm),
                for (final (index, form) in _variants.indexed) ...[
                  _VariantEditor(
                    form: form,
                    onBarcode: _fillFromBarcode,
                    fields: fields,
                    hasError: state.variantIndex == index,
                    onRemove: _variants.length > 1
                        ? () => setState(() {
                            _variants.removeAt(index).dispose();
                          })
                        : null,
                    onAttributeChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: OrdoSpacing.md),
                ],
                OrdoButton.secondary(
                  label: l10n.catalogAddVariant,
                  onPressed: () =>
                      setState(() => _variants.add(_VariantForm())),
                ),
                if (generalError != null) ...[
                  const SizedBox(height: OrdoSpacing.md),
                  Text(
                    generalError,
                    style: OrdoTypography.bodySmall.copyWith(
                      color: OrdoColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: OrdoSpacing.xl),
                OrdoButton(
                  label: l10n.catalogSave,
                  onPressed: state.isSaving ? null : _save,
                ),
              ],
            ),
    );
  }
}
