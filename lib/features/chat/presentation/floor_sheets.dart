import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: child,
      ),
    );

void _toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Выложить товар со своей точки в группу этажа.
Future<void> showPostOfferSheet(BuildContext context, String chatId) =>
    _sheet(context, _PostOfferSheet(chatId: chatId));

/// Забрать товар по карточке на свою точку.
Future<void> showTakeSheet(BuildContext context, ChatOffer offer) =>
    _sheet(context, _TakeSheet(offer: offer));

class _PostOfferSheet extends ConsumerStatefulWidget {
  const new({required this.chatId});

  final String chatId;

  @override
  ConsumerState<_PostOfferSheet> createState() => _PostOfferSheetState();
}

class _PostOfferSheetState extends ConsumerState<_PostOfferSheet> {
  StockVariant? _variant;
  var _qty = 1;
  final _price = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await showVariantPicker(context);
    if (picked == null || !mounted) return;
    setState(() => _variant = picked);
  }

  Future<void> _post() async {
    final l10n = AppLocalizations.of(context);
    final variant = _variant;
    final location = ref.read(currentLocationProvider);
    final price = parseSom(_price.text);
    if (variant == null || location == null || price == null) return;
    setState(() => _busy = true);
    final result = await ref
        .read(floorRepositoryProvider)
        .postOffer(
          chatId: widget.chatId,
          locationId: location.id,
          variantId: variant.variantId,
          qty: _qty,
          price: price,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        _toast(context, floorErrorText(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final variant = _variant;
    final price = parseSom(_price.text);
    final ready =
        !_busy && variant != null && price != null && price.isPositive;
    return Padding(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chatOfferAdd, style: OrdoTypography.title),
          const SizedBox(height: OrdoSpacing.md),
          OrdoGroup(
            margin: EdgeInsets.zero,
            children: [
              OrdoRow(
                leading: const OrdoIconTile(Icons.inventory_2_outlined),
                title: variant?.title ?? l10n.chatOfferPick,
                onTap: _busy ? null : _pick,
              ),
              OrdoRow(
                title: l10n.chatOfferQty,
                trailing: OrdoStepper(
                  value: _qty,
                  lessLabel: l10n.opsLess,
                  moreLabel: l10n.opsMore,
                  onChanged: (v) => setState(() => _qty = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoTextField(
            controller: _price,
            label: l10n.chatOfferPrice,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.chatOfferPost,
            loading: _busy,
            onPressed: ready ? _post : null,
          ),
        ],
      ),
    );
  }
}

class _TakeSheet extends ConsumerStatefulWidget {
  const new({required this.offer});

  final ChatOffer offer;

  @override
  ConsumerState<_TakeSheet> createState() => _TakeSheetState();
}

class _TakeSheetState extends ConsumerState<_TakeSheet> {
  var _qty = 1;
  var _busy = false;

  Future<void> _take() async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    setState(() => _busy = true);
    final result = await ref
        .read(floorRepositoryProvider)
        .takeOffer(
          offerId: widget.offer.id,
          locationId: location.id,
          qty: _qty,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        _toast(context, floorErrorText(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offer = widget.offer;
    final location = ref.watch(currentLocationProvider);
    return Padding(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chatTakeTitle(offer.orgName), style: OrdoTypography.title),
          const SizedBox(height: OrdoSpacing.md),
          OrdoGroup(
            margin: EdgeInsets.zero,
            children: [
              OrdoRow(
                leading: const OrdoIconTile(Icons.smartphone_outlined),
                title: offer.title,
                subtitle: l10n.chatOfferPlace(
                  offer.qtyLeft,
                  offer.locationName,
                ),
              ),
              if (offer.qtyLeft > 1)
                OrdoRow(
                  title: l10n.chatOfferQty,
                  trailing: OrdoStepper(
                    value: _qty,
                    max: offer.qtyLeft,
                    lessLabel: l10n.opsLess,
                    moreLabel: l10n.opsMore,
                    onChanged: (v) => setState(() => _qty = v),
                  ),
                ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          Text(
            l10n.chatTakeNote(offer.orgName),
            style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.chatTakeConfirm(_qty, offer.price.times(_qty).format()),
            loading: _busy,
            onPressed: _busy || location == null ? null : _take,
          ),
        ],
      ),
    );
  }
}
