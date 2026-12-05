import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Телефон по IMEI: состояние, цены, сколько лежит на складе.
class UnitScreen extends ConsumerWidget {
  const new({required this.unitId, required this.onSell, super.key});

  final String unitId;

  /// Продать этот телефон: открыть кассу с ним в чеке.
  final ValueChanged<SerialUnit> onSell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(serialUnitProvider(unitId)).value;
    final seesCosts = ref.watch(seesCostsProvider).value ?? false;
    if (unit == null) {
      return const Scaffold(backgroundColor: OrdoColors.background);
    }
    final onHand = unit.status.isOnHand;
    final days = DateTime.now().toUtc().difference(unit.receivedAt).inDays;
    String imei(String? v) => switch (v) {
      final value? => Imei.parse(value).valueOrNull?.display ?? value,
      null => '—',
    };
    final margin = switch (unit.cost) {
      final cost? when cost.currency == unit.variant.salePrice.currency =>
        unit.variant.salePrice - cost,
      _ => null,
    };

    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        centerTitle: true,
        title: _StatusChip(
          text: onHand ? l10n.unitOnHand(unit.locationName) : l10n.unitSold,
          ok: onHand,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          OrdoCard(
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: OrdoColors.surfaceSunken,
                    borderRadius: OrdoRadii.lgAll,
                  ),
                  child: const Icon(Icons.smartphone, size: 32),
                ),
                const SizedBox(width: OrdoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        unit.variant.productName,
                        style: OrdoTypography.title,
                      ),
                      if (unit.variant.variantName.isNotEmpty)
                        Text(
                          unit.variant.variantName,
                          style: OrdoTypography.bodySmall.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      const SizedBox(height: OrdoSpacing.xs),
                      Wrap(
                        spacing: OrdoSpacing.xs,
                        children: [
                          _Tag(switch (unit.condition) {
                            UnitCondition.newUnit => l10n.conditionNew,
                            UnitCondition.used => l10n.conditionUsed,
                            UnitCondition.refurbished =>
                              l10n.conditionRefurbished,
                          }),
                          if (unit.variant.warrantyMonths case final m?)
                            _Tag(l10n.unitWarranty(m)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Fact(
                  label: l10n.unitImei,
                  value: unit.imei2 == null
                      ? imei(unit.imei1)
                      : '${imei(unit.imei1)}\n${imei(unit.imei2)}',
                ),
                if (unit.batteryPct case final pct?)
                  _Fact(label: l10n.unitBattery, value: '$pct%'),
                if (onHand)
                  _Fact(
                    label: l10n.unitDaysInStock,
                    value: l10n.unitDays(days),
                  ),
              ],
            ),
          ),
          if (seesCosts) ...[
            const SizedBox(height: OrdoSpacing.sm),
            OrdoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.unitPrices,
                          style: OrdoTypography.subtitle,
                        ),
                      ),
                      const Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: OrdoColors.muted,
                      ),
                      const SizedBox(width: OrdoSpacing.xxs),
                      Text(
                        l10n.unitOwnerOnly,
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: OrdoSpacing.md),
                  Row(
                    children: [
                      _Price(
                        label: l10n.unitCost,
                        value: unit.cost?.format() ?? '—',
                      ),
                      _Price(
                        label: l10n.unitRetail,
                        value: unit.variant.salePrice.format(),
                        note: l10n.unitMin(unit.variant.minPrice.format()),
                      ),
                      _Price(
                        label: l10n.unitMargin,
                        value: margin?.format() ?? '—',
                        note: _percent(margin, unit.variant.salePrice),
                        accent: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: onHand
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.screen),
                child: OrdoButton(
                  label: l10n.unitSell,
                  onPressed: () => onSell(unit),
                ),
              ),
            )
          : null,
    );
  }

  static String? _percent(Money? margin, Money price) {
    if (margin == null || price.amountMinor == 0) return null;
    final tenths = margin.amountMinor * 1000 ~/ price.amountMinor;
    return '${tenths ~/ 10},${(tenths % 10).abs()}%';
  }
}

class _StatusChip extends StatelessWidget {
  const new({required this.text, required this.ok});

  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.md,
      vertical: OrdoSpacing.xs + 2,
    ),
    decoration: const BoxDecoration(
      color: OrdoColors.surface,
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: ok ? OrdoColors.success : OrdoColors.muted,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: OrdoSpacing.xs + 2),
        Text(text, style: OrdoTypography.caption),
      ],
    ),
  );
}

class _Tag extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.sm,
      vertical: OrdoSpacing.xxs,
    ),
    decoration: const BoxDecoration(
      color: OrdoColors.background,
      borderRadius: OrdoRadii.smAll,
    ),
    child: Text(text, style: OrdoTypography.caption),
  );
}

class _Fact extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
          ),
        ),
        Text(value, textAlign: TextAlign.right, style: OrdoTypography.label),
      ],
    ),
  );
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
        Text(
          value,
          style: OrdoTypography.amountSmall.copyWith(
            color: accent ? OrdoColors.success : null,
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
