import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_info_screen.dart';
import 'package:ordo/features/chat/presentation/chat_presence.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Шапка переписки: сколько непрочитано в других чатах, с кем говорим,
/// звонок, если номер известен, и поиск. Остальное — в «О чате».
class ChatHeader extends ConsumerWidget {
  const new({
    required this.chat,
    required this.title,
    required this.palette,
    required this.onSearch,
    super.key,
  });

  final ChatSummary? chat;
  final String title;
  final ChatPalette palette;

  /// Открыть поиск по переписке.
  final VoidCallback onSearch;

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

  void _info(BuildContext context, ChatSummary chat, String? phone) =>
      unawaited(
        Navigator.of(context)
            .push(
              MaterialPageRoute<bool>(
                builder: (_) => ChatInfoScreen(chatId: chat.id, phone: phone),
              ),
            )
            // В «О чате» нажали «Поиск».
            .then((search) {
              if (search ?? false) onSearch();
            }),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chat = this.chat;
    final secret = chat?.isIncognito ?? false;
    final phone = chat == null || secret ? null : _phone(ref, chat);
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
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.xs,
        vertical: OrdoSpacing.xs,
      ),
      child: Row(
        children: [
          _Back(unread: others, color: palette.action),
          // Касание имени или фото — «О чате».
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: chat == null ? null : () => _info(context, chat, phone),
              child: Row(
                children: [
                  if (chat != null)
                    ChatAvatar(
                      chat: chat,
                      title: title,
                      size: 42,
                      online: isOnline(seenAt, now),
                      ring: palette.bar,
                    ),
                  const SizedBox(width: OrdoSpacing.md - 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OrdoTypography.head.copyWith(
                            color: palette.text,
                          ),
                        ),
                        if (chat != null)
                          Text(
                            _subtitle(l10n, chat, status),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OrdoTypography.footnote.copyWith(
                              color: secret || isOnline(seenAt, now)
                                  ? palette.action
                                  : palette.dim,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (phone != null && phone.isNotEmpty)
            _Button(
              icon: OrdoIcons.callOutlined,
              label: l10n.chatCall(title),
              color: palette.action,
              onTap: () => unawaited(callPhone(phone)),
            ),
          _Button(
            icon: OrdoIcons.search,
            label: l10n.chatFind,
            color: palette.action,
            onTap: onSearch,
          ),
        ],
      ),
    );
  }

  String _subtitle(AppLocalizations l10n, ChatSummary chat, String? status) {
    if (chat.ttl case final ttl?) {
      return l10n.chatIncognitoLine(chatTtlText(l10n, ttl));
    }
    if (status == null) return chatSubtitle(l10n, chat);
    return chat.isClient ? l10n.chatOnlineMarket(status) : status;
  }
}

/// «Назад» и сколько непрочитано в остальных чатах.
class _Back extends StatelessWidget {
  const new({required this.unread, required this.color});

  final int unread;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).chatBack,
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
            Icon(OrdoIcons.arrowBackIosNew, color: color),
            if (unread > 0) ...[
              OrdoCounter(unread, calm: true),
              const SizedBox(width: OrdoSpacing.sm),
            ],
          ],
        ),
      ),
    ),
  );
}

class _Button extends StatelessWidget {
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
    constraints: const BoxConstraints.tightFor(
      width: OrdoSizes.controlSmall,
      height: OrdoSizes.minTouchTarget,
    ),
    padding: EdgeInsets.zero,
    icon: Icon(icon, size: OrdoSizes.icon, color: color),
  );
}
