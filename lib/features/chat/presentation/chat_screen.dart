import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/platform/screen_guard.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_attach_sheet.dart';
import 'package:ordo/features/chat/presentation/chat_backdrop.dart';
import 'package:ordo/features/chat/presentation/chat_bars.dart';
import 'package:ordo/features/chat/presentation/chat_composer.dart';
import 'package:ordo/features/chat/presentation/chat_header.dart';
import 'package:ordo/features/chat/presentation/chat_look_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_messages_view.dart';
import 'package:ordo/features/chat/presentation/chat_sending.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/circle_recorder.dart';
import 'package:ordo/features/chat/presentation/floor_sheets.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/features/chat/presentation/incognito_widgets.dart';
import 'package:ordo/features/chat/presentation/mention_suggestions.dart';
import 'package:ordo/features/chat/presentation/message_menu.dart';
import 'package:ordo/features/chat/presentation/quick_replies.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
import 'package:ordo/features/market/market.dart';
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
  late final ChatDrafts _drafts;

  /// Систему не спросишь, вернёмся ли: свернули — черновик уже на диске.
  late final AppLifecycleListener _lifecycle;
  late final _text = TextEditingController(
    text: ref.read(chatDraftsProvider)[widget.chatId],
  );
  final _focus = FocusNode();
  final _messages = GlobalKey<ChatMessagesViewState>();

  /// Кого позвали, пока набирали. Кого потом стёрли — отсеется при отправке.
  final _mentions = <ChatMention>[];

  ChatMessage? _replyTo;
  ChatMessage? _editing;

  /// Идёт запись голосового: полоса записи вместо поля ввода.
  bool _recording = false;
  bool _searching = false;

  late final _sending = ChatSending(ref, widget.chatId);

  @override
  void initState() {
    super.initState();
    // До разборки экрана: в dispose читать провайдеры уже нельзя.
    _drafts = ref.read(chatDraftsProvider.notifier);
    _lifecycle = AppLifecycleListener(
      onHide: () => _drafts.put(widget.chatId, _draft),
    );
    // Инкогнито не попадает ни на снимок экрана, ни в список программ.
    ref.listenManual(chatProvider(widget.chatId), (_, chat) {
      if (chat.value?.isIncognito ?? false) {
        unawaited(ScreenGuard.set(on: true));
      }
    }, fireImmediately: true);
  }

  /// Начатое исправление черновиком не становится.
  String get _draft => _editing == null ? _text.text : '';

  @override
  void dispose() {
    _lifecycle.dispose();
    final draft = _draft;
    // Список чатов под нами слушает черновики: менять их посреди разборки
    // экрана нельзя.
    final chatId = widget.chatId;
    scheduleMicrotask(() => _drafts.put(chatId, draft));
    unawaited(ScreenGuard.set(on: false));
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty) return;
    final chats = ref.read(chatRepositoryProvider);
    final reply = _replyTo?.id;
    final editing = _editing;
    final mentions = [
      for (final m in _mentions)
        if (text.contains('@${m.name}')) m,
    ];
    _text.clear();
    _mentions.clear();
    setState(() {
      _replyTo = null;
      _editing = null;
    });
    if (editing != null) return await chats.edit(editing.id, text);
    _messages.currentState?.toBottom();
    await chats.send(widget.chatId, text, replyTo: reply, mentions: mentions);
  }

  Future<void> _attach(ChatSummary chat) async {
    final attachment = await showAttachSheet(
      context,
      chat: chat,
      onOffer: chat.kind == ChatKind.floor
          ? () => unawaited(showPostOfferSheet(context, widget.chatId))
          : null,
    );
    if (!mounted) return;
    switch (attachment) {
      case null:
        return;
      case AttachedText(:final text):
        // Вставляем в поле, а не отправляем: человек может дописать.
        final draft = _text.text.trim();
        _text.text = draft.isEmpty ? text : '$draft\n$text';
      case final other:
        await _sending.attachment(other);
    }
  }

  Future<void> _circle() async {
    setState(() => _recording = false);
    // Иначе после съёмки клавиатура выскочит поверх переписки.
    FocusScope.of(context).unfocus();
    final video = await recordCircle(context);
    if (video != null) await _sending.circle(video);
  }

  void _reply(ChatMessage message) {
    setState(() {
      if (_editing != null) _text.clear();
      _editing = null;
      _replyTo = message;
    });
    // Ответить — значит писать: клавиатура сразу.
    _focus.requestFocus();
  }

  Future<void> _menu(ChatMessage message, ChatSummary chat) async {
    final l10n = AppLocalizations.of(context);
    final chats = ref.read(chatRepositoryProvider);
    final action = await showMessageMenu(
      context,
      message: message,
      chat: chat,
      onReact: (reaction) => unawaited(chats.react(message, reaction)),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case MessageAction.reply:
        _reply(message);
      case MessageAction.copy:
        await Clipboard.setData(ClipboardData(text: message.body));
        if (mounted) _toast(l10n.chatCopied);
      case MessageAction.edit:
        setState(() {
          _replyTo = null;
          _editing = message;
          _text.text = message.body;
        });
        _focus.requestFocus();
      case MessageAction.pin:
        await _pin(message.id);
      case MessageAction.unpin:
        await _pin(null);
      case MessageAction.delete:
        await chats.delete(message.id);
    }
  }

  Future<void> _pin(String? messageId) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(chatRepositoryProvider)
        .pinMessage(widget.chatId, messageId);
    if (!mounted) return;
    if (result case Err(:final failure)) _toast(chatErrorText(l10n, failure));
  }

  Future<void> _show(String messageId) async {
    final l10n = AppLocalizations.of(context);
    final shown = await _messages.currentState?.show(messageId) ?? false;
    if (!shown && mounted) _toast(l10n.chatMessageGone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider(widget.chatId)).value;
    final incognito = chat?.isIncognito ?? false;
    final skin = ChatSkin.of(
      ref.watch(chatLooksModelProvider).of(widget.chatId),
      incognito: incognito,
    );
    final palette = skin.palette;
    final title = chat == null ? widget.fallbackTitle : chatTitle(l10n, chat);
    final pinned = chat?.pinnedMessageId;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (palette.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: OrdoColors.transparent),
      child: Scaffold(
        backgroundColor: palette.bar,
        body: SafeArea(
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: OrdoMotion.of(context, OrdoMotion.fast),
                child: _searching
                    ? ChatSearchBar(
                        chatId: widget.chatId,
                        palette: palette,
                        onShow: (id) => unawaited(_show(id)),
                        onClose: () => setState(() => _searching = false),
                      )
                    : ChatHeader(
                        chat: chat,
                        title: title,
                        palette: palette,
                        onSearch: () => setState(() => _searching = true),
                      ),
              ),
              const TorgStrip(),
              if (pinned != null)
                ChatPinnedBar(
                  text: chat?.pinnedText ?? l10n.chatPinnedOld,
                  palette: palette,
                  onTap: () => unawaited(_show(pinned)),
                  onUnpin: chat!.canPin ? () => unawaited(_pin(null)) : null,
                )
              else if (chat?.kind == ChatKind.floor)
                FloorPinned(palette: palette),
              if (chat != null && chat.isClient)
                ShopOrderBanner(orgId: chat.orgId, orderId: chat.orderId),
              Expanded(
                child: ChatBackdrop(
                  skin: skin,
                  child: ChatMessagesView(
                    key: _messages,
                    chatId: widget.chatId,
                    chat: chat,
                    skin: skin,
                    onReply: _reply,
                    onMenu: (message) => unawaited(_menu(message, chat!)),
                    empty: incognito
                        ? IncognitoNote(palette: palette)
                        : _Empty(palette: palette, text: l10n.chatNoMessages),
                  ),
                ),
              ),
              if (chat != null && !chat.canWrite)
                _ReadOnly(palette: palette)
              else if (_recording)
                VoiceRecorderBar(
                  palette: palette,
                  onCancel: () => setState(() => _recording = false),
                  onCircle: incognito ? null : _circle,
                  onSend: (note) {
                    setState(() => _recording = false);
                    unawaited(_sending.voice(note));
                  },
                )
              else
                _composer(chat, skin),
            ],
          ),
        ),
      ),
    );
  }

  Widget _composer(ChatSummary? chat, ChatSkin skin) {
    final incognito = chat?.isIncognito ?? false;
    return ChatComposer(
      controller: _text,
      focusNode: _focus,
      onSend: _send,
      skin: skin,
      replyTo: _replyTo,
      editing: _editing,
      onCancelReply: () => setState(() {
        if (_editing != null) _text.clear();
        _replyTo = null;
        _editing = null;
      }),
      above: switch (chat) {
        final chat? when chat.isGroup => MentionSuggestions(
          controller: _text,
          people: ref.watch(chatPeopleProvider(chat.id)).value ?? const [],
          palette: skin.palette,
          onPicked: _mentions.add,
        ),
        final chat? when chat.isClient => QuickRepliesBar(
          controller: _text,
          palette: skin.palette,
        ),
        _ => null,
      },
      leading: incognito
          ? IncognitoTimer(chat: chat!, palette: skin.palette)
          : null,
      // Фото и файлы пережили бы сообщение в чужой галерее.
      onAttach: chat == null || incognito ? null : () => _attach(chat),
      // Голос можно: его файл закрывается вместе с сообщением.
      onRecord: chat == null ? null : () => setState(() => _recording = true),
      onCircle: chat == null || incognito ? null : _circle,
    );
  }
}

class _Empty extends StatelessWidget {
  const new({required this.palette, required this.text});

  final ChatPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.all(OrdoSpacing.xl),
      padding: const EdgeInsets.all(OrdoSpacing.xl),
      constraints: const BoxConstraints(maxWidth: 300),
      decoration: BoxDecoration(
        color: palette.bar.withValues(alpha: 0.86),
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: OrdoSpacing.md,
        children: [
          Icon(OrdoIcons.chatBubbleOutline, size: 40, color: palette.action),
          Text(
            text,
            textAlign: TextAlign.center,
            style: OrdoTypography.subhead.copyWith(color: palette.dim),
          ),
        ],
      ),
    ),
  );
}

/// Вместо поля ввода в группе, где пишут только администраторы.
class _ReadOnly extends StatelessWidget {
  const new({required this.palette});

  final ChatPalette palette;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 64),
    alignment: Alignment.center,
    padding: const EdgeInsets.all(OrdoSpacing.md),
    decoration: BoxDecoration(
      color: palette.bar,
      border: Border(top: BorderSide(color: palette.line)),
    ),
    child: Text(
      AppLocalizations.of(context).chatAdminsOnlyNote,
      textAlign: TextAlign.center,
      style: OrdoTypography.subhead.copyWith(color: palette.dim),
    ),
  );
}
