import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/stock_ops_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Фильтр списка ревизии: на полке в тысячу позиций нужен быстрый ответ
/// «что ещё не нашли».
enum CountFilter {
  all,

  /// Ещё не отмечено или отмечено меньше учёта.
  missing,

  /// Не сходится: недостача или лишнее.
  diff;

  bool accepts(CountStatus status) => switch (this) {
    CountFilter.all => true,
    CountFilter.missing =>
      status == CountStatus.pending || status == CountStatus.short,
    CountFilter.diff =>
      status == CountStatus.short || status == CountStatus.extra,
  };
}

String countFilterLabel(AppLocalizations l10n, CountFilter filter) =>
    switch (filter) {
      CountFilter.all => l10n.opsCountFilterAll,
      CountFilter.missing => l10n.opsCountFilterMissing,
      CountFilter.diff => l10n.opsCountFilterDiff,
    };

/// Бирюзовая плита сверху: «Отмечено 12 из 40», полоска и расхождения.
class CountSummaryCard extends StatelessWidget {
  const new({required this.items, super.key});

  final List<CountItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = countProgress(items);
    final result = CountResult.fromItems(items, Currency.kgs);
    final share = progress.expected == 0
        ? 0.0
        : progress.counted / progress.expected;
    final muted = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );
    return Container(
      padding: const EdgeInsets.all(OrdoSpacing.xlg),
      decoration: const BoxDecoration(
        gradient: OrdoGradients.primary,
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.opsCountMarked, style: muted),
          Text(
            l10n.opsCountProgress(progress.counted, progress.expected),
            style: OrdoTypography.title1.copyWith(color: OrdoColors.onGraphite),
          ),
          const SizedBox(height: OrdoSpacing.md),
          ClipRRect(
            borderRadius: OrdoRadii.pillAll,
            child: SizedBox(
              height: OrdoSpacing.sm - 2,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: OrdoColors.glassOnDark),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: share.clamp(0, 1),
                    child: const ColoredBox(color: OrdoColors.accent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          Row(
            children: [
              Expanded(
                child: _Figure(
                  label: l10n.opsCountShort,
                  value: result.shortageQty == 0
                      ? '0'
                      : l10n.opsCountQtySum(
                          result.shortageQty,
                          result.shortage.format(),
                        ),
                  alert: result.shortageQty > 0,
                ),
              ),
              Expanded(
                child: _Figure(
                  label: l10n.opsCountExtra,
                  value: result.surplusQty == 0
                      ? '0'
                      : l10n.opsCountQtySum(
                          result.surplusQty,
                          result.surplus.format(),
                        ),
                  alert: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const new({required this.label, required this.value, required this.alert});

  final String label;
  final String value;
  final bool alert;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: OrdoTypography.footnote.copyWith(
          color: OrdoColors.onPrimaryMuted,
        ),
      ),
      Text(
        value,
        maxLines: 2,
        style: OrdoTypography.head.copyWith(
          color: alert ? OrdoColors.dangerOnDark : OrdoColors.onGraphite,
        ),
      ),
    ],
  );
}

/// Строка ревизии внутри общей белой группы. [first] и [last] скругляют
/// края: список ленивый, обычная группа его бы построила целиком.
class CountRow extends StatelessWidget {
  const new({
    required this.item,
    required this.first,
    required this.last,
    required this.onCounted,
    super.key,
  });

  final CountItem item;
  final bool first;
  final bool last;
  final ValueChanged<int> onCounted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, color) = switch (item.status) {
      CountStatus.pending => (
        OrdoIcons.radioButtonUnchecked,
        OrdoColors.border,
      ),
      CountStatus.short => (OrdoIcons.remove, OrdoColors.warning),
      CountStatus.matched => (OrdoIcons.check, OrdoColors.success),
      CountStatus.extra => (OrdoIcons.add, OrdoColors.warning),
    };
    const radius = Radius.circular(OrdoRadii.lg);
    final imei = item.imei;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: BorderRadius.vertical(
          top: first ? radius : Radius.zero,
          bottom: last ? radius : Radius.zero,
        ),
      ),
      child: Column(
        children: [
          OrdoRow(
            leading: OrdoIconTile(
              icon,
              color: color,
              iconColor: item.status == CountStatus.pending
                  ? OrdoColors.muted
                  : OrdoColors.onGraphite,
            ),
            title: item.variant.title,
            subtitle: imei != null
                ? opsImeiTail(l10n, imei)
                : l10n.opsCountOf(item.counted, item.expected),
            trailing: item.unitId != null
                ? Switch(
                    value: item.counted > 0,
                    onChanged: (found) => onCounted(found ? 1 : 0),
                  )
                : OpsQtyStepper(value: item.counted, onChanged: onCounted),
          ),
          if (!last)
            Container(
              height: 0.5,
              margin: const EdgeInsets.only(left: OrdoSpacing.lg),
              color: OrdoColors.border,
            ),
        ],
      ),
    );
  }
}

/// Итог перед проведением: всё сходится или недостача и излишек.
/// `true` — провести.
Future<bool> showCountConfirm(BuildContext context, CountResult result) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showOrdoSheet<bool>(
    context: context,
    backgroundColor: OrdoColors.background,
    shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: OrdoSpacing.sm),
            Text(l10n.opsCountFinish, style: OrdoTypography.title2),
            const SizedBox(height: OrdoSpacing.md),
            if (result.matches)
              Text(
                l10n.opsCountMatches,
                style: OrdoTypography.body.copyWith(color: OrdoColors.success),
              ),
            if (result.shortageQty > 0)
              Text(
                l10n.opsCountShortage(
                  result.shortage.format(),
                  result.shortageQty,
                ),
                style: OrdoTypography.body.copyWith(color: OrdoColors.danger),
              ),
            if (result.surplusQty > 0)
              Text(
                l10n.opsCountSurplus(
                  result.surplus.format(),
                  result.surplusQty,
                ),
                style: OrdoTypography.body,
              ),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.opsCountConfirmHint,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.xl),
            OrdoButton(
              label: l10n.opsCountConfirm,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            OrdoButton.secondary(
              label: l10n.opsCountKeepGoing,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return ok ?? false;
}
