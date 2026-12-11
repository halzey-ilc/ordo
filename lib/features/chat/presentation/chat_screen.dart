import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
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
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(chat: chat, title: title),
            const Divider(height: 1, color: OrdoColors.border),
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
                        return _Bubble(
                          key: ValueKey(message.id),
                          message: message,
                          showName:
                              showNames &&
                              !message.mine &&
                              previous?.senderId != message.senderId,
                        );
                      },
                    ),
            ),
            _Composer(controller: _text, onSend: _send),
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
                    chatSubtitle(l10n, chat),
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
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

class _Bubble extends StatelessWidget {
  const new({required this.message, required this.showName, super.key});

  final ChatMessage message;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = message.mine;
    final foreground = mine ? OrdoColors.onGraphite : OrdoColors.graphite;
    const radius = Radius.circular(OrdoRadii.lg);
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          // Ширина списка, а не экрана: на планшете список может быть уже.
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.8),
          child: Container(
            margin: const EdgeInsets.only(top: OrdoSpacing.sm),
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.md,
              OrdoSpacing.sm,
              OrdoSpacing.md,
              OrdoSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: mine ? OrdoColors.primary : OrdoColors.surface,
              // Хвостик со стороны автора, как в привычных мессенджерах.
              borderRadius: BorderRadius.only(
                topLeft: radius,
                topRight: radius,
                bottomLeft: mine
                    ? radius
                    : const Radius.circular(OrdoRadii.sm / 2),
                bottomRight: mine
                    ? const Radius.circular(OrdoRadii.sm / 2)
                    : radius,
              ),
            ),
            // По ширине текста, а не всей строки: время прижато вправо
            // внутри пузыря и не растягивает его.
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showName)
                    Text(
                      message.fromBuyer
                          ? l10n.chatBuyer
                          : message.senderName ?? l10n.chatNoName,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.primary,
                        fontWeight: OrdoTypography.semibold,
                      ),
                    ),
                  Text(
                    message.body,
                    style: OrdoTypography.body.copyWith(color: foreground),
                  ),
                  Text(
                    DateFormat.Hm('ru').format(message.createdAt),
                    textAlign: TextAlign.right,
                    style: OrdoTypography.caption.copyWith(
                      color: mine
                          ? OrdoColors.onPrimaryMuted
                          : OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Поле «Сообщение» и круглая кнопка отправки.
class _Composer extends StatelessWidget {
  const new({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: OrdoColors.surface,
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.screen,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              style: OrdoTypography.body,
              decoration: InputDecoration(
                hintText: l10n.chatMessageHint,
                counterText: '',
                filled: true,
                fillColor: OrdoColors.background,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.lg,
                  vertical: OrdoSpacing.md,
                ),
                border: _noBorder,
                enabledBorder: _noBorder,
                focusedBorder: _noBorder,
              ),
            ),
          ),
          const SizedBox(width: OrdoSpacing.sm),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => IconButton.filled(
              tooltip: l10n.chatSend,
              onPressed: controller.text.trim().isEmpty ? null : onSend,
              style: IconButton.styleFrom(
                backgroundColor: OrdoColors.accent,
                foregroundColor: OrdoColors.graphite,
                minimumSize: const Size.square(OrdoSizes.controlSmall),
              ),
              icon: const Icon(Icons.arrow_upward),
            ),
          ),
        ],
      ),
    );
  }
}

const _noBorder = OutlineInputBorder(
  borderRadius: OrdoRadii.pillAll,
  borderSide: BorderSide.none,
);
