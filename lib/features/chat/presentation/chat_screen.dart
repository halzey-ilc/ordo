import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/floor_sheets.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Переписка (F-21 глазами магазина, F-24 глазами покупателя).
///
/// [fallbackTitle] — название, пока сам чат не пришёл синхронизацией:
/// чат, только что созданный на сервере, появляется на устройстве не сразу.
class ChatScreen extends ConsumerStatefulWidget {
  const new({required this.chatId, required this.fallbackTitle, super.key});

  final String chatId;
  final String fallbackTitle;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Открыт чат — новые сообщения прочитаны, в том числе пришедшие потом.
    ref.listenManual(
      chatMessagesProvider(widget.chatId),
      (_, _) =>
          unawaited(ref.read(chatRepositoryProvider).markRead(widget.chatId)),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty) return;
    _text.clear();
    await ref.read(chatRepositoryProvider).send(widget.chatId, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider(widget.chatId)).value;
    final messages =
        ref.watch(chatMessagesProvider(widget.chatId)).value ??
        const <ChatMessage>[];
    final title = chat == null ? widget.fallbackTitle : chatTitle(l10n, chat);
    // Имена авторов нужны там, где пишут больше двух людей.
    final showNames = chat != null && chat.kind != ChatKind.direct;
    final floor = chat?.kind == ChatKind.floor;
    final offers = floor
        ? ref.watch(chatOffersProvider(widget.chatId)).value ?? const {}
        : const <String, ChatOffer>{};
    final deals = floor
        ? ref.watch(chatDealsProvider(widget.chatId)).value ?? const {}
        : const <String, InterstoreDeal>{};
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(chat: chat, title: title),
            const Divider(height: 1, color: OrdoColors.border),
            if (floor) const FloorPinned(),
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(OrdoSpacing.xl),
                        child: Text(
                          l10n.chatNoMessages,
                          textAlign: TextAlign.center,
                          style: OrdoTypography.subhead.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      // Снизу вверх: новое сообщение у поля ввода, список
                      // не прыгает при открытии.
                      reverse: true,
                      padding: const EdgeInsets.all(OrdoSpacing.screen),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[messages.length - 1 - index];
                        final previous = index + 1 < messages.length
                            ? messages[messages.length - 2 - index]
                            : null;
                        final key = ValueKey(message.id);
                        switch (message.kind) {
                          case MessageKind.offer:
                            final offer = offers[message.refId];
                            if (offer == null) return SizedBox.shrink(key: key);
                            return OfferCard(
                              key: key,
                              offer: offer,
                              message: message,
                              onTake: () =>
                                  unawaited(showTakeSheet(context, offer)),
                            );
                          case MessageKind.deal:
                            final deal = deals[message.refId];
                            if (deal == null) return SizedBox.shrink(key: key);
                            return DealNote(key: key, deal: deal);
                          case MessageKind.text:
                        }
                        return ChatBubble(
                          key: key,
                          message: message,
                          showName:
                              showNames &&
                              !message.mine &&
                              previous?.senderId != message.senderId,
                        );
                      },
                    ),
            ),
            ChatComposer(
              controller: _text,
              onSend: _send,
              attachLabel: l10n.chatOfferAdd,
              onAttach: floor
                  ? () => unawaited(showPostOfferSheet(context, widget.chatId))
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.chat, required this.title});

  final ChatSummary? chat;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = this.chat;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.xs,
        OrdoSpacing.xs,
        OrdoSpacing.screen,
        OrdoSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.chatBack,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.chevron_left, color: OrdoColors.primary),
          ),
          if (chat != null) ChatAvatar(chat: chat, title: title),
          const SizedBox(width: OrdoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.head,
                ),
                if (chat != null)
                  Text(
                    switch (chat.inviteCode) {
                      final code? =>
                        '${chatSubtitle(l10n, chat)} · '
                            '${l10n.chatFloorCode(code)}',
                      null => chatSubtitle(l10n, chat),
                    },
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
              ],
            ),
          ),
          if (chat?.inviteCode case final code?)
            IconButton(
              tooltip: l10n.chatFloorCode(code),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(l10n.chatFloorCodeCopied)),
                  );
              },
              icon: const Icon(Icons.copy_outlined, color: OrdoColors.primary),
            ),
        ],
      ),
    );
  }
}
