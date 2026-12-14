import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/stock/domain/goods_draft.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Поля формы «Товар вручную».
class GoodsFields {
  final name = TextEditingController();
  final imei = TextEditingController();
  final imei2 = TextEditingController();
  final price = TextEditingController();
  final cost = TextEditingController();
  final minPrice = TextEditingController();
  final variant = TextEditingController();
  final brand = TextEditingController();
  final barcode = TextEditingController();
  final warranty = TextEditingController();
  final nameFocus = FocusNode();
  final imeiFocus = FocusNode();

  List<TextEditingController> get _all => [
    name,
    imei,
    imei2,
    price,
    cost,
    minPrice,
    variant,
    brand,
    barcode,
    warranty,
  ];

  void clear() {
    for (final c in _all) {
      c.clear();
    }
  }

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    nameFocus.dispose();
    imeiFocus.dispose();
  }
}

String goodsProblemText(AppLocalizations l10n, GoodsProblem problem) =>
    switch (problem) {
      GoodsProblem.name => l10n.catalogErrorNameEmpty,
      GoodsProblem.imei || GoodsProblem.imei2 => l10n.goodsErrorImei,
      GoodsProblem.price || GoodsProblem.cost => l10n.goodsErrorPrice,
      GoodsProblem.minPrice => l10n.catalogErrorMinPrice,
      GoodsProblem.warranty => l10n.catalogErrorWarranty,
      GoodsProblem.imeiTaken => l10n.receiptRepeatTitle,
      GoodsProblem.notAllowed => l10n.goodsErrorNotAllowed,
      GoodsProblem.noLocation => l10n.receiptErrorNoLocation,
      GoodsProblem.failed => l10n.catalogErrorSave,
    };

/// IMEI: сам расставляет пробелы, считает цифры и сразу говорит, верен ли.
class GoodsImeiRow extends StatefulWidget {
  const new({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.error,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? error;

  @override
  State<GoodsImeiRow> createState() => _GoodsImeiRowState();
}

class _GoodsImeiRowState extends State<GoodsImeiRow> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final digits = widget.controller.text.replaceAll(RegExp(r'\D'), '');
    final valid = Imei.parse(digits).isOk;
    return OrdoFieldRow(
      label: widget.label,
      hint: l10n.goodsImeiHint,
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: const [ImeiInputFormatter()],
      error:
          widget.error ??
          (digits.length == 15 && !valid ? l10n.goodsErrorImei : null),
      onChanged: (_) {
        setState(() {});
        widget.onChanged();
      },
      trailing: valid
          ? const Icon(OrdoIcons.check, size: 20, color: OrdoColors.success)
          : digits.isEmpty
          ? null
          : Text(
              '${digits.length}/15',
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
    );
  }
}

/// «35 209900 176148 1» по мере ввода: так же, как на коробке.
class ImeiInputFormatter extends TextInputFormatter {
  const new();

  static const _breaks = {2, 8, 14};

  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue v) {
    final digits = v.text.replaceAll(RegExp(r'\D'), '');
    final cut = digits.length > 15 ? digits.substring(0, 15) : digits;
    final cursor = v.selection.baseOffset < 0
        ? cut.length
        : v.text
              .substring(0, v.selection.baseOffset)
              .replaceAll(RegExp(r'\D'), '')
              .length
              .clamp(0, cut.length);
    final out = StringBuffer();
    var offset = cursor;
    for (var i = 0; i < cut.length; i++) {
      if (_breaks.contains(i)) {
        out.write(' ');
        if (i < cursor) offset++;
      }
      out.write(cut[i]);
    }
    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

class GoodsMoneyRow extends StatelessWidget {
  const new({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.error,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? hint;
  final String? error;

  @override
  Widget build(BuildContext context) => OrdoFieldRow(
    label: label,
    hint: hint ?? AppLocalizations.of(context).goodsPriceHint,
    controller: controller,
    suffix: AppLocalizations.of(context).goodsSom,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    error: error,
    onChanged: (_) => onChanged(),
  );
}

class GoodsQtyRow extends StatelessWidget {
  const new({required this.value, required this.onChanged, super.key});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: OrdoSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.cashierQtyLabel,
              style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
            ),
          ),
          OrdoStepper(
            value: value,
            lessLabel: l10n.cashierLess,
            moreLabel: l10n.cashierMore,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// Похожие товары каталога: одно касание вместо всей формы.
class GoodsSuggestions extends StatelessWidget {
  const new({required this.items, required this.onPick, super.key});

  final List<StockVariant> items;
  final ValueChanged<StockVariant> onPick;

  @override
  Widget build(BuildContext context) => OrdoAnimatedSize(
    alignment: Alignment.topCenter,
    child: items.isEmpty
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.only(top: OrdoSpacing.sm),
            child: SizedBox(
              height: OrdoSizes.compactControl,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: OrdoSpacing.sm),
                itemBuilder: (context, i) => OrdoChip(
                  label: items[i].title,
                  selected: false,
                  onSelected: (_) => onPick(items[i]),
                ),
              ),
            ),
          ),
  );
}

/// «Подробнее»: тихая строка, а не ещё одна большая кнопка.
class GoodsMoreButton extends StatelessWidget {
  const new({required this.open, required this.onTap, super.key});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      expanded: open,
      child: Pressable(
        onPressed: onTap,
        child: SizedBox(
          height: OrdoSizes.minTouchTarget,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: OrdoSpacing.xs,
            children: [
              Text(
                open ? l10n.goodsLess : l10n.goodsMore,
                style: OrdoTypography.label.copyWith(color: OrdoColors.primary),
              ),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: OrdoMotion.of(context, OrdoMotion.base),
                curve: OrdoMotion.curve,
                child: const Icon(
                  OrdoIcons.expandMore,
                  size: 20,
                  color: OrdoColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Расширенный режим: всё, что можно заполнить потом.
class GoodsDetails extends ConsumerWidget {
  const new({
    required this.fields,
    required this.serial,
    required this.known,
    required this.categoryId,
    required this.onCategory,
    required this.errorOf,
    super.key,
  });

  final GoodsFields fields;
  final bool serial;

  /// Товар из каталога: его карточка уже заполнена.
  final bool known;
  final String? categoryId;
  final ValueChanged<String?> onCategory;
  final String? Function(Set<GoodsProblem> fields) errorOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(catalogCategoriesProvider).value ?? const [];
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrdoGroup(
          children: [
            if (serial)
              GoodsImeiRow(
                label: l10n.goodsImei2,
                controller: fields.imei2,
                error: errorOf({GoodsProblem.imei2}),
                onChanged: () {},
              ),
            if (!known) ...[
              OrdoFieldRow(
                label: serial ? l10n.goodsMemory : l10n.catalogVariantName,
                hint: serial
                    ? l10n.catalogVariantNameHint
                    : l10n.goodsVariantHint,
                controller: fields.variant,
              ),
              OrdoFieldRow(
                label: l10n.catalogBrand,
                controller: fields.brand,
                textCapitalization: TextCapitalization.words,
              ),
              GoodsMoneyRow(
                label: l10n.catalogMinPrice,
                hint: '',
                controller: fields.minPrice,
                error: errorOf({GoodsProblem.minPrice}),
                onChanged: () {},
              ),
              OrdoFieldRow(
                label: l10n.catalogWarrantyInput,
                controller: fields.warranty,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                error: errorOf({GoodsProblem.warranty}),
              ),
              OrdoFieldRow(
                label: l10n.catalogBarcode,
                controller: fields.barcode,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
              ),
            ],
          ],
        ),
        if (!known) ...[
          OrdoSectionHeader(l10n.catalogCategory),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
            child: Wrap(
              spacing: OrdoSpacing.sm,
              runSpacing: OrdoSpacing.sm,
              children: [
                for (final category in categories)
                  OrdoChip(
                    label: category.name,
                    selected: categoryId == category.id,
                    onSelected: (on) => onCategory(on ? category.id : null),
                  ),
                OrdoChip(
                  label: l10n.catalogNewCategoryShort,
                  selected: false,
                  onSelected: (_) async {
                    final created = await showNewCategoryDialog(context, ref);
                    if (created != null) onCategory(created.id);
                  },
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: OrdoSpacing.md),
      ],
    );
  }
}
