import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Текст ошибки группы этажа для людей.
String floorErrorText(AppLocalizations l10n, Object error) => switch (error) {
  FloorRejected(reason: FloorRejection.notInStock) => l10n.chatErrorNotInStock,
  FloorRejected(reason: FloorRejection.ownShop) => l10n.chatErrorOwnShop,
  FloorRejected(reason: FloorRejection.unknownCode) =>
    l10n.chatFloorUnknownCode,
  FloorRejected() => l10n.chatErrorInvalid,
  _ => chatErrorText(l10n, error),
};

/// Закреплённое правило группы этажа под шапкой.
class FloorPinned extends StatelessWidget {
  const new({this.palette = ChatPalette.mint, super.key});

  final ChatPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.bar,
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.screen,
        vertical: OrdoSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(OrdoIcons.pushPinOutlined, size: 18, color: palette.action),
          const SizedBox(width: OrdoSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.chatFloorPinned} · ',
                    style: const TextStyle(fontWeight: OrdoTypography.semibold),
                  ),
                  TextSpan(text: l10n.chatFloorRule),
                ],
              ),
              style: OrdoTypography.footnote.copyWith(color: palette.dim),
            ),
          ),
        ],
      ),
    );
  }
}

/// Карточка товара «для своих» в переписке.
class OfferCard extends StatelessWidget {
  const new({
    required this.offer,
    required this.message,
    required this.onTake,
    this.palette = ChatPalette.mint,
    super.key,
  });

  final ChatOffer offer;
  final ChatMessage message;
  final VoidCallback? onTake;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = message.mine;
    final from = message.senderName ?? offer.orgName;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(top: OrdoSpacing.sm),
        padding: const EdgeInsets.all(OrdoSpacing.md),
        decoration: BoxDecoration(
          color: palette.other,
          borderRadius: BorderRadius.circular(OrdoRadii.lg),
          border: Border.all(color: palette.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chatOfferFrom(from),
              style: OrdoTypography.footnote.copyWith(
                color: palette.action,
                fontWeight: OrdoTypography.semibold,
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                const OrdoIconTile(OrdoIcons.smartphoneOutlined),
                const SizedBox(width: OrdoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: OrdoTypography.head.copyWith(
                          color: palette.text,
                        ),
                      ),
                      Text(
                        l10n.chatOfferPlace(offer.qtyLeft, offer.locationName),
                        style: OrdoTypography.footnote.copyWith(
                          color: palette.dim,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.chatOfferForOwn,
                        style: OrdoTypography.caption.copyWith(
                          color: palette.dim,
                        ),
                      ),
                      Text(
                        offer.price.format(),
                        style: OrdoTypography.amountSmall.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ],
                  ),
                ),
                if (offer.soldOut)
                  OrdoBadge(l10n.chatOfferSoldOut, tone: OrdoBadgeTone.offline)
                else if (offer.ownShop)
                  OrdoBadge(l10n.chatOfferYours)
                else
                  OrdoButton.small(
                    label: l10n.chatOfferTake,
                    variant: OrdoButtonVariant.primary,
                    onPressed: onTake,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Сделка в переписке: кто забрал и кто кому должен.
class DealNote extends StatelessWidget {
  const new({required this.deal, this.palette = ChatPalette.mint, super.key});

  final InterstoreDeal deal;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = OrdoTypography.footnote.copyWith(color: palette.dim);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.sm),
      child: Column(
        children: [
          Text(
            l10n.chatDealTaken(
              deal.takerName ?? l10n.chatDealSomeone,
              deal.qty,
            ),
            textAlign: TextAlign.center,
            style: muted,
          ),
          const SizedBox(height: OrdoSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: OrdoSpacing.md,
              vertical: OrdoSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: palette.other,
              borderRadius: BorderRadius.circular(OrdoRadii.md),
            ),
            child: Column(
              children: [
                Text(
                  l10n.chatDealDone(deal.qty, deal.buyerName),
                  textAlign: TextAlign.center,
                  style: OrdoTypography.footnote.copyWith(color: palette.text),
                ),
                Text(
                  deal.open
                      ? l10n.chatDealOwes(
                          deal.buyerName,
                          deal.sellerName,
                          deal.left.format(),
                        )
                      : l10n.chatDealPaid(deal.buyerName, deal.sellerName),
                  textAlign: TextAlign.center,
                  style: OrdoTypography.footnote.copyWith(
                    color: palette.action,
                    fontWeight: OrdoTypography.semibold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «Мы должны магазинам» в «Деньгах»: открытые сделки группы этажа.
/// Пусто — раздела нет вовсе.
class FloorPayablesSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final deals = ref.watch(floorPayablesProvider).value ?? const [];
    if (deals.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
          child: OrdoSectionHeader(l10n.moneyOweShops),
        ),
        OrdoGroup(
          children: [
            for (final deal in deals)
              OrdoRow(
                leading: OrdoAvatar(deal.sellerName),
                title: deal.sellerName,
                subtitle: l10n.moneyOweShopLine(deal.title, deal.qty),
                trailing: Text(
                  deal.left.format(),
                  style: OrdoTypography.amountSmall,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
