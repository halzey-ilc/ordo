import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Строка-предупреждение над чеком: обмен, смена не открыта.
class CashierBanner extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.action,
    required this.onAction,
    this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
    child: OrdoGroup(
      children: [
        OrdoRow(
          leading: OrdoIconTile(
            icon,
            color: OrdoColors.offlineContainer,
            iconColor: OrdoColors.offline,
          ),
          title: title,
          subtitle: subtitle,
          // Кнопка под текстом: рядом он сжимался в столбик по слову.
          below: OrdoButton.small(label: action, onPressed: onAction),
        ),
      ],
    ),
  );
}

/// Строка товара в чеке. Свайп влево — убрать.
class CashierLineTile extends StatelessWidget {
  const new({
    required this.line,
    required this.onTap,
    required this.onRemove,
    this.onQty,
    super.key,
  });

  final CartLine line;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  /// Счётчик штук. `null` — телефон по IMEI: он всегда один.
  final ValueChanged<int>? onQty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imei = switch (line.imei) {
      final v? when v.length > 4 => '…${v.substring(v.length - 4)}',
      final v? => v,
      null => null,
    };
    final details = [
      if (imei != null) l10n.cashierImei(imei),
      if (line.variant.warrantyMonths case final m?) l10n.unitWarranty(m),
      if (line.belowMin) l10n.cashierBelowMin,
    ].join(' · ');
    return Dismissible(
      key: ObjectKey(line),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: OrdoSpacing.lg),
        color: OrdoColors.danger,
        child: const Icon(
          OrdoIcons.deleteOutline,
          color: OrdoColors.onGraphite,
        ),
      ),
      child: Pressable(
        onPressed: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OrdoSpacing.lg,
            vertical: OrdoSpacing.md,
          ),
          child: Row(
            spacing: OrdoSpacing.md,
            children: [
              VariantArt(line.variant),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.variant.title,
                      style: OrdoTypography.callout.copyWith(
                        fontWeight: OrdoTypography.medium,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    if (onQty case final set?)
                      OrdoStepper(
                        value: line.qty,
                        lessLabel: l10n.cashierLess,
                        moreLabel: l10n.cashierMore,
                        compact: true,
                        onChanged: set,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  OrdoPrice(
                    line.total,
                    style: OrdoTypography.head,
                    showUnit: false,
                  ),
                  if (line.discount != null)
                    Text(
                      line.gross.format(),
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CashierTradeInTile extends StatelessWidget {
  const new({required this.trade, required this.onRemove, super.key});

  final TradeIn trade;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = [
      l10n.conditionUsed,
      if (trade.batteryPct case final pct?) l10n.cashierBattery(pct),
      l10n.cashierToStock,
    ].join(' · ');
    return Dismissible(
      key: ObjectKey(trade),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: OrdoSpacing.lg),
        color: OrdoColors.danger,
        child: const Icon(
          OrdoIcons.deleteOutline,
          color: OrdoColors.onGraphite,
        ),
      ),
      child: OrdoRow(
        title: l10n.cashierTradeInLine(trade.variant.title),
        subtitle: details,
        trailing: Text(
          (-trade.valuation).format(),
          style: OrdoTypography.head.copyWith(color: OrdoColors.success),
        ),
      ),
    );
  }
}
