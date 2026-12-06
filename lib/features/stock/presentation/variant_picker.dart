import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Выбор варианта из каталога поиском. [serial] — только телефоны (`true`),
/// только штучные (`false`) или все (`null`).
Future<StockVariant?> showVariantPicker(BuildContext context, {bool? serial}) =>
    showModalBottomSheet<StockVariant>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
      ),
      builder: (_) => _VariantPicker(serial: serial),
    );

class _VariantPicker extends ConsumerStatefulWidget {
  const new({required this.serial});

  final bool? serial;

  @override
  ConsumerState<_VariantPicker> createState() => _VariantPickerState();
}

class _VariantPickerState extends ConsumerState<_VariantPicker> {
  List<StockVariant> _items = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_search(''));
  }

  Future<void> _search(String query) async {
    final items = await ref
        .read(stockRepositoryProvider)
        .searchVariants(query, serial: widget.serial);
    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Padding(
        padding: EdgeInsets.only(
          left: OrdoSpacing.screen,
          right: OrdoSpacing.screen,
          top: OrdoSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.pickerTitle, style: OrdoTypography.title),
            const SizedBox(height: OrdoSpacing.md),
            OrdoTextField(
              label: l10n.catalogSearch,
              hint: l10n.catalogSearchHint,
              autofocus: true,
              onChanged: (q) => unawaited(_search(q)),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Expanded(
              child: _items.isEmpty
                  ? Center(
                      child: Text(
                        l10n.catalogNothingFound,
                        style: OrdoTypography.body.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: OrdoSpacing.xs),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Pressable(
                          onPressed: () => Navigator.of(context).pop(item),
                          child: OrdoCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: OrdoTypography.label,
                                  ),
                                ),
                                Text(
                                  item.salePrice.format(),
                                  style: OrdoTypography.amountSmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
