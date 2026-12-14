import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Цены одним касанием и «Другая» для своей.
class TorgPriceChips extends StatelessWidget {
  const new({
    required this.prices,
    required this.selected,
    required this.onSelected,
    this.onOwn,
    super.key,
  });

  final List<Money> prices;
  final Money? selected;
  final ValueChanged<Money> onSelected;
  final VoidCallback? onOwn;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: OrdoSpacing.sm,
    runSpacing: OrdoSpacing.sm,
    children: [
      for (final price in prices)
        TorgChip(
          label: price.format(),
          selected: price == selected,
          onPressed: () => onSelected(price),
        ),
      if (onOwn case final own?)
        TorgChip(
          label: AppLocalizations.of(context).torgOwnPrice,
          onPressed: own,
        ),
    ],
  );
}

/// Капсула на тёмном табло Торга.
class TorgChip extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Pressable(
      onPressed: onPressed,
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.fast),
        curve: OrdoMotion.curve,
        constraints: const BoxConstraints(minHeight: OrdoSizes.controlSmall),
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.lg,
          vertical: OrdoSpacing.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? OrdoColors.torgSignal
              : OrdoColors.torgSurfaceRaised,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Text(
          label,
          style: OrdoTypography.label.copyWith(
            color: selected ? OrdoColors.torgBackground : OrdoColors.torgText,
          ),
        ),
      ),
    ),
  );
}

/// Своя цена числом; `null` — передумали.
Future<Money?> showTorgPriceDialog(
  BuildContext context, {
  required String title,
  Money? initial,
}) => showDialog<Money>(
  context: context,
  builder: (_) => _PriceDialog(title: title, initial: initial),
);

class _PriceDialog extends StatefulWidget {
  const new({required this.title, this.initial});

  final String title;
  final Money? initial;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _price = TextEditingController(
    text: switch (widget.initial) {
      final p? => '${p.amountMinor ~/ 100}',
      null => '',
    },
  );

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _submit() {
    final price = parseSom(_price.text);
    if (price == null || !price.isPositive) return;
    Navigator.of(context).pop(price);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: OrdoTextField(
        label: l10n.torgPriceField,
        controller: _price,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.torgPriceDone)),
      ],
    );
  }
}
