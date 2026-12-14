import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/torg_haggle.dart';
import 'package:ordo/features/market/presentation/torg_price_pick.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Покупатель выбирает, сколько попросить; `null` — передумал.
Future<Money?> showTorgAskSheet(
  BuildContext context, {
  required TorgOffer offer,
  required TorgKind kind,
  Money? budget,
}) => showOrdoSheet<Money>(
  context: context,
  backgroundColor: OrdoColors.torgSurface,
  shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
  builder: (_) => _AskSheet(offer: offer, kind: kind, budget: budget),
);

class _AskSheet extends StatefulWidget {
  const new({required this.offer, required this.kind, this.budget});

  final TorgOffer offer;
  final TorgKind kind;
  final Money? budget;

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  late final List<Money> _quick = quickAsks(
    widget.offer.price,
    kind: widget.kind,
    budget: widget.budget,
  );
  late Money? _price = _quick.firstOrNull;

  Future<void> _own() async {
    final price = await showTorgPriceDialog(
      context,
      title: AppLocalizations.of(context).torgAskTitle,
    );
    if (price != null && mounted) setState(() => _price = price);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final price = _price;
    final current = widget.offer.price;
    final useful =
        price != null &&
        (widget.kind == TorgKind.tradeIn ? price > current : price < current);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xlg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.torgAskTitle,
              style: OrdoTypography.title1.copyWith(color: OrdoColors.torgText),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              l10n.torgAskHint(widget.offer.shopName, current.format()),
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.torgDim),
            ),
            const SizedBox(height: OrdoSpacing.xlg),
            TorgPriceChips(
              prices: {..._quick, ?price}.toList(),
              selected: price,
              onSelected: (p) => setState(() => _price = p),
              onOwn: _own,
            ),
            const SizedBox(height: OrdoSpacing.xlg),
            OrdoButton(
              label: price == null
                  ? l10n.torgOwnPrice
                  : l10n.torgAskSend(price.format()),
              onPressed: price == null
                  ? _own
                  : useful
                  ? () => Navigator.of(context).pop(price)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
