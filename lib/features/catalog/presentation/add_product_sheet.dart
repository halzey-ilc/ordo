import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

Future<void> showAddProductSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
      ),
      builder: (_) => const AddProductSheet(),
    );

/// Форма нового товара: название, способ учёта, цена.
class AddProductSheet extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<AddProductSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  ProductTracking _tracking = .quantity;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final saved = await ref
        .read(addProductViewModelProvider.notifier)
        .submit(name: _name.text, price: _price.text, tracking: _tracking);
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(addProductViewModelProvider);
    final error = state.error;
    final nameError = switch (error) {
      ProductNameEmpty() => l10n.catalogErrorNameEmpty,
      ProductNameTooLong() => l10n.catalogErrorNameTooLong(
        NewProduct.maxNameLength,
      ),
      CatalogNoOrganization() => l10n.catalogErrorNoOrganization,
      _ => null,
    };
    final priceError = error is ProductPriceInvalid
        ? l10n.catalogErrorPriceInvalid
        : null;

    return Padding(
      padding: EdgeInsets.only(
        left: OrdoSpacing.screen,
        right: OrdoSpacing.screen,
        top: OrdoSpacing.xl,
        bottom: MediaQuery.viewInsetsOf(context).bottom + OrdoSpacing.screen,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.catalogAddProduct, style: OrdoTypography.title),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoTextField(
            label: l10n.catalogProductName,
            hint: l10n.catalogProductNameHint,
            controller: _name,
            errorText: nameError,
            textInputAction: TextInputAction.next,
            autofocus: true,
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoSegmentedControl<ProductTracking>(
            segments: [
              OrdoSegment(
                value: .quantity,
                label: l10n.catalogTrackingQuantity,
              ),
              OrdoSegment(value: .serial, label: l10n.catalogTrackingSerial),
            ],
            selected: _tracking,
            onChanged: (value) => setState(() => _tracking = value),
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoTextField(
            label: l10n.catalogProductPrice,
            controller: _price,
            errorText: priceError,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.catalogSave,
            onPressed: state.isSaving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
