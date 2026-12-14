import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/phone.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/product_art.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Связаться»: готовый вопрос о товаре и чат Ordo с магазином.
Future<void> showMarketContact(BuildContext context, MarketOffer offer) =>
    showOrdoSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => _ContactSheet(offer: offer),
    );

class _ContactSheet extends ConsumerStatefulWidget {
  const new({required this.offer});

  final MarketOffer offer;

  @override
  ConsumerState<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends ConsumerState<_ContactSheet> {
  TextEditingController? _text;
  bool _busy = false;

  /// Чат, куда ушёл вопрос.
  String? _chatId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text ??= TextEditingController(
      text: AppLocalizations.of(context)
          .marketContactText(widget.offer.title, widget.offer.price.format()),
    );
  }

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    setState(() => _busy = true);
    final chatId = await askShop(
      context,
      ref,
      orgId: widget.offer.orgId,
      message: _text!.text,
    );
    if (mounted) {
      setState(() {
        _busy = false;
        _chatId = chatId;
      });
    }
  }

  Future<void> _openChat() => openShopChat(
    context,
    ref,
    orgId: widget.offer.orgId,
    shopName: widget.offer.shopName,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offer = widget.offer;
    final contact = ref.watch(shopContactProvider(offer.orgId)).value;
    final phone = contact?.phone;
    final online = contact?.online ?? false;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          0,
          OrdoSpacing.lg,
          OrdoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Person(name: contact?.name ?? offer.shopName, online: online),
                const SizedBox(width: OrdoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [?contact?.name, offer.shopName].join(', '),
                        style: OrdoTypography.title2,
                      ),
                      Text(
                        switch ((online, contact?.replyMinutes)) {
                          (true, final m?) => l10n.marketOnlineReplies(m),
                          (true, null) => l10n.marketOnline,
                          (false, final m?) => l10n.marketReplies(m),
                          (false, null) =>
                            offer.locationAddress ?? offer.locationName,
                        },
                        style: OrdoTypography.footnote.copyWith(
                          color: !online && contact?.replyMinutes == null
                              ? OrdoColors.muted
                              : OrdoColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.lg),
            if (_chatId != null)
              _Asked(shop: contact?.name ?? offer.shopName, onOpen: _openChat)
            else ...[
              Container(
                padding: const EdgeInsets.all(OrdoSpacing.md),
                decoration: const BoxDecoration(
                  color: OrdoColors.surface,
                  borderRadius: OrdoRadii.lgAll,
                ),
                child: Row(
                  children: [
                    ProductArt(
                      offer: offer,
                      photoPath: offer.photoPath,
                      height: 72,
                    ),
                    const SizedBox(width: OrdoSpacing.md),
                    Expanded(
                      child: TextField(
                        controller: _text,
                        minLines: 2,
                        maxLines: 5,
                        style: OrdoTypography.callout,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(
                label: l10n.marketContactAsk,
                loading: _busy,
                onPressed: _ask,
              ),
            ],
            if (phone != null) ...[
              const SizedBox(height: OrdoSpacing.md),
              Row(
                spacing: OrdoSpacing.sm,
                children: [
                  _Way(
                    icon: OrdoIcons.whatsapp,
                    color: OrdoColors.whatsapp,
                    label: l10n.marketWhatsApp,
                    onTap: () => openWhatsApp(phone, _text!.text),
                  ),
                  _Way(
                    icon: OrdoIcons.telegram,
                    color: OrdoColors.telegram,
                    label: l10n.marketTelegram,
                    onTap: () => openTelegramPhone(phone),
                  ),
                  _Way(
                    icon: OrdoIcons.callOutlined,
                    color: OrdoColors.primary,
                    label: l10n.marketCall,
                    onTap: () => openDialer(phone),
                  ),
                ],
              ),
            ],
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              phone == null ? l10n.marketContactNote : l10n.marketPhoneNote,
              textAlign: TextAlign.center,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Кто ответит: имя и зелёная точка, пока магазин в приложении.
class _Person extends StatelessWidget {
  const new({required this.name, required this.online});

  final String name;
  final bool online;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      OrdoAvatar(name, size: 52, colorful: true),
      if (online)
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: OrdoColors.success,
              shape: BoxShape.circle,
              border: Border.all(color: OrdoColors.background, width: 2),
            ),
          ),
        ),
    ],
  );
}

class _Asked extends StatelessWidget {
  const new({required this.shop, required this.onOpen});

  final String shop;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(OrdoSpacing.lg),
        decoration: const BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.lgAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.marketAsked, style: OrdoTypography.head),
            Text(
              l10n.marketAskedHint(shop),
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton(
              label: l10n.marketOpenChat,
              variant: OrdoButtonVariant.tonal,
              onPressed: onOpen,
            ),
          ],
        ),
      ),
    );
  }
}

/// WhatsApp, Telegram или звонок: магазин увидит номер покупателя.
class _Way extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Pressable(
      onPressed: onTap,
      child: Container(
        height: 84,
        decoration: const BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.lgAll,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, size: 22, color: OrdoColors.onGraphite),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(label, style: OrdoTypography.caption),
          ],
        ),
      ),
    ),
  );
}
