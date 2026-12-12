import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/unit_story.dart';
import 'package:ordo/features/stock/presentation/price_tag_sheet.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/unit_hero.dart';
import 'package:ordo/features/stock/presentation/unit_parts.dart';
import 'package:ordo/features/stock/presentation/unit_photo_add.dart';
import 'package:ordo/features/stock/presentation/unit_timeline.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Телефон по IMEI: фото, цена, проверка номера и вся его жизнь.
class UnitScreen extends ConsumerStatefulWidget {
  const new({required this.unitId, required this.onSell, super.key});

  final String unitId;

  /// Продать этот телефон: открыть кассу с ним в чеке.
  final ValueChanged<SerialUnit> onSell;

  @override
  ConsumerState<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends ConsumerState<UnitScreen> {
  bool _adding = false;

  Future<void> _addPhoto(SerialUnit unit) async {
    setState(() => _adding = true);
    try {
      await addUnitPhoto(context, ref, unit);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.unitId;
    final unit = ref.watch(serialUnitProvider(id)).value;
    final seesCosts = ref.watch(seesCostsProvider).value ?? false;
    final photos =
        ref.watch(unitPhotosProvider(id)).value ?? const <UnitPhoto>[];
    // Сервер добавляет имена и бронь; без сети остаётся история с телефона.
    final story = ref.watch(unitStoryProvider(id)).value ?? const UnitStory();
    final history = story.enrich(
      ref.watch(unitHistoryProvider(id)).value ?? const [],
    );
    if (unit == null) {
      return const Scaffold(backgroundColor: OrdoColors.background);
    }
    final onHand = unit.status.isOnHand;
    final variant = unit.variant;
    final days = DateTime.now().toUtc().difference(unit.receivedAt).inDays;
    final numbers = [
      for (final value in [?unit.imei1, ?unit.imei2])
        (value, Imei.parse(value).valueOrNull?.display ?? value),
    ];
    final valid =
        unit.imei1 != null && Imei.parse(unit.imei1!).valueOrNull != null;
    final neverSold =
        onHand &&
        history.isNotEmpty &&
        history.every((e) => e.kind != UnitEventKind.sold);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: OrdoColors.background,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            UnitHero(
              unit: unit,
              photos: photos,
              busy: _adding,
              onAddPhoto: onHand ? () => _addPhoto(unit) : null,
            ),
            // Лист заходит на тёмную витрину скруглёнными углами.
            ColoredBox(
              color: OrdoColors.graphite,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: OrdoColors.background,
                  borderRadius: OrdoRadii.sheetTop,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(OrdoSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: OrdoSpacing.md - 2,
                    children: [
                      _Title(unit: unit),
                      if (numbers.isNotEmpty) UnitImeiCard(numbers: numbers),
                      Wrap(
                        spacing: OrdoSpacing.sm,
                        runSpacing: OrdoSpacing.xs,
                        children: [
                          // Отметка только по факту: код прошёл проверку и в
                          // истории нет продажи.
                          if (valid) UnitTag(l10n.unitImeiValid, ok: true),
                          if (neverSold) UnitTag(l10n.unitNeverSold, ok: true),
                          if (variant.warrantyMonths case final m?)
                            UnitTag(l10n.unitWarranty(m)),
                          if (unit.batteryPct case final pct?)
                            UnitTag(l10n.cashierBattery(pct)),
                          if (onHand)
                            UnitTag(
                              '${l10n.unitDaysInStock} ${l10n.unitDays(days)}',
                            ),
                        ],
                      ),
                      if (history.isNotEmpty)
                        UnitTimeline(
                          events: history,
                          boxPhoto: photos.any((p) => p.isBox),
                        ),
                      if (seesCosts) UnitPricesCard(unit: unit),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: onHand
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(OrdoSpacing.screen),
                  child: Row(
                    spacing: OrdoSpacing.sm,
                    children: [
                      Expanded(
                        child: OrdoButton.secondary(
                          label: l10n.unitPriceTag,
                          onPressed: () => showPriceTag(context, unit),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: OrdoButton(
                          label: l10n.unitSellFor(variant.salePrice.format()),
                          onPressed: () => widget.onSell(unit),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// Название и цена одной строкой, под ними цвет, состояние и место.
class _Title extends StatelessWidget {
  const new({required this.unit});

  final SerialUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final variant = unit.variant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(variant.productName, style: OrdoTypography.title1),
              ),
            ),
            const SizedBox(width: OrdoSpacing.sm),
            Text(variant.salePrice.format(), style: OrdoTypography.title1),
          ],
        ),
        const SizedBox(height: OrdoSpacing.xxs),
        Text(
          [
            if (variant.variantName.isNotEmpty) variant.variantName,
            conditionLabel(l10n, unit.condition),
            if (unit.status.isOnHand) unit.locationName else l10n.unitSold,
          ].join(' · '),
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
        ),
      ],
    );
  }
}
