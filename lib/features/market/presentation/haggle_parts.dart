import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/torg_arena.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Шапка тёмных экранов Торга: назад и чей сейчас ход.
PreferredSizeWidget haggleBar(
  BuildContext context,
  String text, {
  bool live = false,
}) => AppBar(
  backgroundColor: OrdoColors.transparent,
  foregroundColor: OrdoColors.torgText,
  centerTitle: true,
  leadingWidth: OrdoSizes.minTouchTarget + OrdoSpacing.md,
  leading: Padding(
    padding: const EdgeInsets.only(left: OrdoSpacing.md),
    child: OrdoCircleButton(
      dark: true,
      icon: OrdoIcons.chevronLeft,
      semanticLabel: AppLocalizations.of(context).chatBack,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  ),
  title: TorgPill(text: text, live: live),
);

/// «Покупатель просит 92 000» крупно; пока не просил — его бюджет.
class HaggleWish extends StatelessWidget {
  const new({required this.request, super.key});

  final ShopRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asks = request.countered;
    final price = asks ? request.buyerPrice : request.target;
    return TorgOfferFrame(
      // Новая просьба прилетает заново.
      key: ValueKey(price),
      selected: asks,
      child: Column(
        children: [
          Text(switch (price) {
            null => l10n.haggleNoBudget,
            _ when asks => l10n.haggleAsks,
            _ => l10n.haggleBudget,
          }, style: OrdoTypography.subhead.copyWith(color: OrdoColors.torgDim)),
          if (price != null)
            Text(
              price.format(),
              style: OrdoTypography.amountMedium.copyWith(
                color: asks ? OrdoColors.torgSignal : OrdoColors.torgText,
              ),
            ),
          // Своими словами покупателя: там бывает важное, чего нет в модели.
          if (request.text.isNotEmpty && request.text != request.model)
            Text(
              request.text,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: OrdoTypography.footnote.copyWith(
                color: OrdoColors.torgDim,
              ),
            ),
        ],
      ),
    );
  }
}

/// Наша цена и лучшая чужая рядом.
class HagglePrices extends StatelessWidget {
  const new({required this.request, super.key});

  final ShopRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: OrdoSpacing.sm,
      children: [
        for (final (title, price, good) in [
          (l10n.haggleOurs, request.myPrice, request.leading),
          (l10n.haggleBest, request.bestPrice, false),
        ])
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(OrdoSpacing.md),
              decoration: const BoxDecoration(
                color: OrdoColors.torgSurface,
                borderRadius: OrdoRadii.lgAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.torgDim,
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      price?.format() ?? '—',
                      style: OrdoTypography.head.copyWith(
                        color: good
                            ? OrdoColors.torgSuccess
                            : OrdoColors.torgText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Крупная цена ответа: минус — уступить, плюс — вернуть, касание — ввести.
class HaggleDial extends StatelessWidget {
  const new({
    required this.price,
    required this.softer,
    required this.harder,
    required this.onChanged,
    required this.onEdit,
    super.key,
  });

  final Money? price;

  /// Цена после шага навстречу покупателю; `null` — дальше нельзя.
  final Money? softer;
  final Money? harder;
  final ValueChanged<Money> onChanged;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Слева всегда «меньше», справа «больше»: в trade-in навстречу — вверх.
    final down = softer != null && price != null && softer! > price!
        ? harder
        : softer;
    final up = identical(down, softer) ? harder : softer;
    Widget step(Money? next, IconData icon, String label) => OrdoCircleButton(
      dark: true,
      icon: icon,
      semanticLabel: label,
      onPressed: next == null ? null : () => onChanged(next),
    );
    return Column(
      children: [
        Text(
          l10n.haggleYours,
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.torgDim),
        ),
        Row(
          children: [
            step(down, OrdoIcons.remove, l10n.haggleLess),
            Expanded(
              child: Pressable(
                semanticLabel: l10n.haggleEditPrice,
                onPressed: onEdit,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: price == null
                      ? Text(
                          '—',
                          style: OrdoTypography.display.copyWith(
                            color: OrdoColors.torgSignal,
                          ),
                        )
                      : TorgPrice(price: price!),
                ),
              ),
            ),
            step(up, OrdoIcons.add, l10n.haggleMore),
          ],
        ),
      ],
    );
  }
}
