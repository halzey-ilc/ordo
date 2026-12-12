import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// IMEI и «Копировать»: номер диктуют и вставляют в поиск.
class UnitImeiCard extends StatelessWidget {
  const new({required this.numbers, super.key});

  /// Номер и его запись группами.
  final List<(String, String)> numbers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.only(
        left: OrdoSpacing.lg,
        right: OrdoSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Column(
        children: [
          for (final (value, display) in numbers)
            Row(
              children: [
                Text(
                  l10n.unitImei,
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
                const SizedBox(width: OrdoSpacing.md),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(display, style: OrdoTypography.label),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: value));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.unitCopied)));
                  },
                  child: Text(l10n.unitCopy),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Отметка с галочкой или без.
class UnitTag extends StatelessWidget {
  const new(this.text, {this.ok = false, super.key});

  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.md,
      vertical: OrdoSpacing.xs + 2,
    ),
    decoration: BoxDecoration(
      color: ok ? OrdoColors.successContainer : OrdoColors.surfaceSunken,
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ok) ...[
          const Icon(OrdoIcons.check, size: 14, color: OrdoColors.success),
          const SizedBox(width: OrdoSpacing.xxs),
        ],
        Text(
          text,
          style: OrdoTypography.caption.copyWith(
            color: ok ? OrdoColors.success : null,
            fontWeight: OrdoTypography.semibold,
          ),
        ),
      ],
    ),
  );
}

/// Закупка, розница и маржа: только тем, кто видит закупочные цены.
class UnitPricesCard extends StatelessWidget {
  const new({required this.unit, super.key});

  final SerialUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final price = unit.variant.salePrice;
    final margin = switch (unit.cost) {
      final cost? when cost.currency == price.currency => price - cost,
      _ => null,
    };
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.unitPrices, style: OrdoTypography.subtitle),
              ),
              const Icon(
                OrdoIcons.lockOutline,
                size: 14,
                color: OrdoColors.muted,
              ),
              const SizedBox(width: OrdoSpacing.xxs),
              Text(
                l10n.unitOwnerOnly,
                style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OrdoSpacing.sm,
            children: [
              _Price(label: l10n.unitCost, value: unit.cost?.format() ?? '—'),
              _Price(
                label: l10n.unitRetail,
                value: price.format(),
                note: l10n.unitMin(unit.variant.minPrice.format()),
              ),
              _Price(
                label: l10n.unitMargin,
                value: margin?.format() ?? '—',
                note: _percent(margin, price),
                accent: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String? _percent(Money? margin, Money price) {
    if (margin == null || price.amountMinor == 0) return null;
    final tenths = margin.amountMinor * 1000 ~/ price.amountMinor;
    return '${tenths ~/ 10},${(tenths % 10).abs()}%';
  }
}

class _Price extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.note,
    this.accent = false,
  });

  final String label;
  final String value;
  final String? note;
  final bool accent;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.xxs),
        // Три суммы в ряд: длинная ужимается, а не наезжает на соседа.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: OrdoTypography.amountSmall.copyWith(
              color: accent ? OrdoColors.success : null,
            ),
          ),
        ),
        if (note case final n?)
          Text(
            n,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
      ],
    ),
  );
}
