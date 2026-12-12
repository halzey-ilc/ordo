import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_info_screen.dart';
import 'package:ordo/features/chat/presentation/chat_palette.dart';
import 'package:ordo/features/chat/presentation/chat_presence.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Шапка переписки: сколько непрочитано в других чатах, с кем говорим,
/// WhatsApp и звонок, если номер известен.
class ChatHeader extends ConsumerWidget {
  const new({
    required this.chat,
    required this.title,
    required this.palette,
    super.key,
  });

  final ChatSummary? chat;
  final String title;
  final ChatPalette palette;

  String? _phone(WidgetRef ref, ChatSummary chat) {
    final org = chat.orgId;
    final order = chat.orderId;
    if (chat.isClient && org != null && order != null) {
      return ref.watch(orderPhoneProvider(org, order)).value;
    }
    if (chat.iAmBuyer && org != null) {
      return ref.watch(shopContactProvider(org)).value?.phone;
    }
    return chat.otherPhone;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chat = this.chat;
    final phone = chat == null || chat.isIncognito ? null : _phone(ref, chat);
    final secret = chat?.isIncognito ?? false;
    final other = chat?.otherUserId;
    final seenAt = other == null || secret
        ? null
        : ref.watch(chatPresenceProvider(other)).value?[other];
    final now = DateTime.now();
    final status = presenceText(l10n, seenAt, now);
    final others = ref.watch(chatUnreadProvider) - (chat?.unread ?? 0);
    return Container(
      decoration: BoxDecoration(
        color: palette.bar,
        border: Border(bottom: BorderSide(color: palette.line, width: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.xs,
        OrdoSpacing.xs,
        OrdoSpacing.sm,
        OrdoSpacing.xs,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n.chatBack,
            child: InkWell(
              borderRadius: OrdoRadii.pillAll,
              onTap: () => Navigator.of(context).maybePop(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: OrdoSizes.controlSmall,
                  minHeight: OrdoSizes.minTouchTarget,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(OrdoIcons.arrowBackIosNew, color: palette.action),
                    if (others > 0) OrdoCounter(others, calm: true),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: OrdoSpacing.xs),
          // Касание имени или фото — «О чате».
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: chat == null
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ChatInfoScreen(chatId: chat.id, phone: phone),
                      ),
                    ),
              child: Row(
                children: [
                  // В инкогнито фото справа, имя по центру с замком.
                  if (chat != null && !secret)
                    ChatAvatar(chat: chat, title: title),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: secret
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (secret) ...[
                              OrdoLockMark(size: 14, color: palette.action),
                              const SizedBox(width: OrdoSpacing.sm),
                            ],
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrdoTypography.head.copyWith(
                                  color: palette.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (chat != null)
                          Text(
                            status == null
                                ? _subtitle(l10n, chat)
                                : chat.isClient
                                ? l10n.chatOnlineMarket(status)
                                : status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OrdoTypography.footnote.copyWith(
                              color: chat.isIncognito
                                  ? palette.action
                                  : isOnline(seenAt, now)
                                  ? OrdoColors.success
                                  : palette.dim,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (chat != null && secret)
                    ChatAvatar(chat: chat, title: title),
                ],
              ),
            ),
          ),
          if (phone != null && phone.isNotEmpty) ...[
            _Round(
              icon: OrdoIcons.whatsapp,
              label: l10n.chatWhatsApp(title),
              color: OrdoColors.success,
              onTap: () => unawaited(openWhatsApp(phone, '')),
            ),
            const SizedBox(width: OrdoSpacing.xs),
            _Round(
              icon: OrdoIcons.callOutlined,
              label: l10n.chatCall(title),
              color: OrdoColors.primary,
              onTap: () => unawaited(callPhone(phone)),
            ),
          ],
        ],
      ),
    );
  }

  String _subtitle(AppLocalizations l10n, ChatSummary chat) {
    if (chat.ttl case final ttl?) {
      return l10n.chatIncognitoLine(chatTtlText(l10n, ttl));
    }
    return chatSubtitle(l10n, chat);
  }
}

class _Round extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: OrdoColors.primaryContainer,
      minimumSize: const Size.square(OrdoSizes.controlSmall),
    ),
    icon: Icon(icon, color: color),
  );
}
