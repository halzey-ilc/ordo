import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

part 'sale_sheets_trade_in.dart';
part 'sale_sheets_customer.dart';

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
);

Future<T?> _sheet<T>(BuildContext context, WidgetBuilder builder) =>
    showOrdoSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: _sheetShape,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: builder(context),
      ),
    );

class _SheetBody extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(OrdoSpacing.screen),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: OrdoTypography.title),
        const SizedBox(height: OrdoSpacing.md),
        ...children,
      ],
    ),
  );
}

/// Выбор конкретного телефона модели по IMEI.
Future<UnitOnHand?> showUnitPicker(
  BuildContext context,
  StockVariant variant,
  List<UnitOnHand> units,
) => _sheet(
  context,
  (context) => _SheetBody(
    title: variant.title,
    children: [
      for (final unit in units)
        ListTile(
          leading: const Icon(OrdoIcons.smartphone),
          title: Text(switch (unit.imei) {
            final v? => Imei.parse(v).valueOrNull?.display ?? v,
            null => '—',
          }, style: OrdoTypography.label),
          onTap: () => Navigator.of(context).pop(unit),
        ),
    ],
  ),
);

/// Количество и цена строки чека.
Future<void> showLineEditor(BuildContext context, int index) =>
    _sheet(context, (_) => _LineEditor(index: index));

class _LineEditor extends ConsumerStatefulWidget {
  const new({required this.index});

  final int index;

  @override
  ConsumerState<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends ConsumerState<_LineEditor> {
  late final CartLine _line = ref
      .read(cashierViewModelProvider)
      .lines[widget.index];
  late int _qty = _line.qty;
  late final _price = TextEditingController(
    text: '${_line.total.amountMinor ~/ _line.qty ~/ 100}',
  );

  final _percent = TextEditingController();

  /// Скидка вводится процентом от розницы, а не ценой.
  bool _byPercent = false;

  @override
  void dispose() {
    _price.dispose();
    _percent.dispose();
    super.dispose();
  }

  /// Цена за штуку: введённая или розница минус процент, округлённая до
  /// целых сомов — продавцы считают без тыйынов.
  Money? get _unitPrice {
    if (!_byPercent) return parseSom(_price.text);
    final percent = int.tryParse(_percent.text.trim());
    if (percent == null || percent < 0 || percent > 100) return null;
    return _line.unitPrice.discountByPercent(percent * 100).roundToMajor();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final price = _unitPrice;
    final canGoBelow = ref.watch(canDiscountBelowMinProvider).value ?? false;
    final belowMin = price != null && price < _line.variant.minPrice;
    return _SheetBody(
      title: _line.variant.title,
      children: [
        if (_line.unitId == null) ...[
          Row(
            children: [
              Expanded(
                child: Text(l10n.cashierQtyLabel, style: OrdoTypography.body),
              ),
              IconButton.outlined(
                tooltip: l10n.cashierLess,
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(OrdoIcons.remove),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  '$_qty',
                  textAlign: TextAlign.center,
                  style: OrdoTypography.title,
                ),
              ),
              IconButton.outlined(
                tooltip: l10n.cashierMore,
                onPressed: () => setState(() => _qty++),
                icon: const Icon(OrdoIcons.add),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
        ],
        OrdoSegmentedControl<bool>(
          segments: [
            OrdoSegment(value: false, label: l10n.cashierByPrice),
            OrdoSegment(value: true, label: l10n.cashierByPercent),
          ],
          selected: _byPercent,
          onChanged: (value) => setState(() => _byPercent = value),
        ),
        const SizedBox(height: OrdoSpacing.md),
        if (_byPercent) ...[
          Wrap(
            spacing: OrdoSpacing.sm,
            children: [
              for (final p in const [3, 5, 10, 15, 20])
                ChoiceChip(
                  label: Text('$p %'),
                  selected: _percent.text == '$p',
                  onSelected: (_) => setState(() => _percent.text = '$p'),
                ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.sm),
        ],
        OrdoTextField(
          label: _byPercent ? l10n.cashierPercentLabel : l10n.cashierPriceLabel,
          controller: _byPercent ? _percent : _price,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          helperText: _byPercent && price != null
              ? l10n.cashierPriceAfterPercent(price.format())
              : null,
          errorText: belowMin
              ? (canGoBelow
                    ? l10n.cashierBelowMinOwner(_line.variant.minPrice.format())
                    : l10n.cashierBelowMinSeller(
                        _line.variant.minPrice.format(),
                      ))
              : null,
        ),
        const SizedBox(height: OrdoSpacing.xs),
        Text(
          l10n.cashierRetail(_line.variant.salePrice.format()),
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: l10n.commonSave,
          onPressed: price == null || (belowMin && !canGoBelow)
              ? null
              : () {
                  ref.read(cashierViewModelProvider.notifier)
                    ..setQty(widget.index, _qty)
                    ..setLineTotal(widget.index, price.times(_qty));
                  Navigator.of(context).pop();
                },
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoButton.secondary(
          label: l10n.cashierRemove,
          onPressed: () {
            ref
                .read(cashierViewModelProvider.notifier)
                .removeLine(widget.index);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

/// Приём телефона в trade-in: модель, IMEI, батарея, оценка.
Future<TradeIn?> showTradeInSheet(BuildContext context, TradeIn? current) =>
    _sheet(context, (_) => _TradeInSheet(current: current));
