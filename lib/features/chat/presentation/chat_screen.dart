import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/chat/presentation/chat_attach_sheet.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_composer.dart';
import 'package:ordo/features/chat/presentation/chat_header.dart';
import 'package:ordo/features/chat/presentation/chat_palette.dart';
import 'package:ordo/features/chat/presentation/chat_sending.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/circle_recorder.dart';
import 'package:ordo/features/chat/presentation/floor_sheets.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/features/chat/presentation/incognito_widgets.dart';
import 'package:ordo/features/chat/presentation/swipe_actions.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/photos/photos.dart';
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
  final _scroll = ScrollController();

  /// Ушли вверх по переписке: показать «вниз».
  final ValueNotifier<bool> _away = ValueNotifier(false);

  final DateTime _opened = DateTime.now();

  /// Уже показанные новые сообщения: второй раз не всплывают.
  final _shown = <String>{};
  ChatMessage? _replyTo;

  /// Идёт запись голосового: полоса записи вместо поля ввода.
  bool _recording = false;

  late final _sending = ChatSending(ref, widget.chatId);

  /// Раз в полминуты убирает с экрана истёкшие сообщения инкогнито.
  Timer? _expiry;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _away.value = _scroll.offset > 500);
    // Открыт чат — новые сообщения прочитаны, в том числе пришедшие потом.
    ref.listenManual(
      chatMessagesProvider(widget.chatId),
      (_, _) =>
          unawaited(ref.read(chatRepositoryProvider).markRead(widget.chatId)),
      fireImmediately: true,
    );
    _expiry = Timer.periodic(const Duration(seconds: 30), (_) {
      final chat = ref.read(chatProvider(widget.chatId)).value;
      if (mounted && (chat?.isIncognito ?? false)) setState(() {});
    });
  }

  @override
  void dispose() {
    _expiry?.cancel();
    _text.dispose();
    _scroll.dispose();
    _away.dispose();
    super.dispose();
  }

  void _toBottom() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: OrdoMotion.of(context, OrdoMotion.sheet),
      curve: OrdoMotion.curve,
    );
  }

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty) return;
    final reply = _replyTo?.id;
    _text.clear();
    setState(() => _replyTo = null);
    _toBottom();
    await ref
        .read(chatRepositoryProvider)
        .send(widget.chatId, text, replyTo: reply);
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

  Future<void> _menu(ChatMessage message, ChatSummary chat) async {
    final l10n = AppLocalizations.of(context);
    final copy = await showOrdoMenu<bool>(
      context,
      items: [
        OrdoMenuItem(
          value: false,
          icon: OrdoIcons.reply,
          title: l10n.chatReply,
        ),
        // Инкогнито не копируется: текст пережил бы само сообщение.
        if (!chat.isIncognito)
          OrdoMenuItem(
            value: true,
            icon: OrdoIcons.copyOutlined,
            color: OrdoColors.offline,
            title: l10n.chatCopy,
          ),
      ],
    );
    if (copy == null || !mounted) return;
    if (copy) {
      await Clipboard.setData(ClipboardData(text: message.body));
    } else {
      setState(() => _replyTo = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider(widget.chatId)).value;
    final now = DateTime.now();
    final messages = [
      for (final m
          in ref.watch(chatMessagesProvider(widget.chatId)).value ??
              const <ChatMessage>[])
        if (!m.expired(now)) m,
    ];
    final incognito = chat?.isIncognito ?? false;
    final palette = incognito ? ChatPalette.incognito : ChatPalette.light;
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (incognito ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: OrdoColors.transparent),
      child: Scaffold(
        backgroundColor: palette.bar,
        body: SafeArea(
          child: Column(
            children: [
              ChatHeader(chat: chat, title: title, palette: palette),
              if (floor) const FloorPinned(),
              if (incognito && messages.isNotEmpty)
                const ColoredBox(
                  color: OrdoColors.torgBackground,
                  child: IncognitoNote(),
                ),
              if (chat != null && chat.isClient)
                ShopOrderBanner(orgId: chat.orgId, orderId: chat.orderId),
              Expanded(
                child: ChatBackdrop(
                  palette: palette,
                  child: messages.isEmpty
                      ? incognito
                            ? const IncognitoNote()
                            : Center(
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
                      : _Conversation(
                          away: _away,
                          onBottom: _toBottom,
                          child: ListView.builder(
                            controller: _scroll,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            findChildIndexCallback: (key) {
                              final id = (key as ValueKey<String>).value;
                              final at = messages.indexWhere((m) => m.id == id);
                              return at < 0 ? null : messages.length - 1 - at;
                            },
                            // Снизу вверх: новое сообщение у поля ввода, список
                            // не прыгает при открытии.
                            reverse: true,
                            padding: const EdgeInsets.all(OrdoSpacing.screen),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message =
                                  messages[messages.length - 1 - index];
                              final previous = index + 1 < messages.length
                                  ? messages[messages.length - 2 - index]
                                  : null;
                              final key = ValueKey(message.id);
                              switch (message.kind) {
                                case MessageKind.offer:
                                  final offer = offers[message.refId];
                                  if (offer == null) {
                                    return SizedBox.shrink(key: key);
                                  }
                                  return OfferCard(
                                    key: key,
                                    offer: offer,
                                    message: message,
                                    onTake: () => unawaited(
                                      showTakeSheet(context, offer),
                                    ),
                                  );
                                case MessageKind.deal:
                                  final deal = deals[message.refId];
                                  if (deal == null) {
                                    return SizedBox.shrink(key: key);
                                  }
                                  return DealNote(key: key, deal: deal);
                                case _:
                              }
                              final newDay =
                                  previous == null ||
                                  !DateUtils.isSameDay(
                                    previous.createdAt,
                                    message.createdAt,
                                  );
                              final next = index > 0
                                  ? messages[messages.length - index]
                                  : null;
                              final fromOther =
                                  showNames &&
                                  !message.mine &&
                                  !message.fromBuyer;
                              final bubble = MessageAppear(
                                key: key,
                                animate:
                                    message.createdAt.isAfter(_opened) &&
                                    _shown.add(message.id),
                                child: SwipeToReply(
                                  onReply: chat == null
                                      ? null
                                      : () =>
                                            setState(() => _replyTo = message),
                                  child: _WithAvatar(
                                    message: fromOther ? message : null,
                                    // Фото — у последнего сообщения подряд.
                                    show: next?.senderId != message.senderId,
                                    child: ChatBubble(
                                      message: message,
                                      palette: palette,
                                      read:
                                          chat?.readAt(message.createdAt) ??
                                          false,
                                      onMenu: chat == null
                                          ? null
                                          : () =>
                                                unawaited(_menu(message, chat)),
                                      // Покупатель в чате один, его видно по
                                      // шапке.
                                      showName:
                                          fromOther &&
                                          (newDay ||
                                              previous.senderId !=
                                                  message.senderId),
                                    ),
                                  ),
                                ),
                              );
                              if (!newDay) return bubble;
                              return Column(
                                key: key,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [ChatDay(message.createdAt), bubble],
                              );
                            },
                          ),
                        ),
                ),
              ),
              if (_recording)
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
                ChatComposer(
                  controller: _text,
                  onSend: _send,
                  palette: palette,
                  replyTo: _replyTo,
                  onCancelReply: () => setState(() => _replyTo = null),
                  leading: incognito ? IncognitoTimer(chat: chat!) : null,
                  // Фото и файлы пережили бы сообщение в чужой галерее.
                  onAttach: chat == null || incognito
                      ? null
                      : () => _attach(chat),
                  // Голос можно: его файл закрывается вместе с сообщением.
                  onRecord: chat == null
                      ? null
                      : () => setState(() => _recording = true),
                  onCircle: chat == null || incognito ? null : _circle,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Переписка и круглая кнопка «вниз» над ней.
class _Conversation extends StatelessWidget {
  const new({required this.away, required this.onBottom, required this.child});

  final ValueListenable<bool> away;
  final VoidCallback onBottom;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned(
        right: OrdoSpacing.md,
        bottom: OrdoSpacing.md,
        child: ValueListenableBuilder(
          valueListenable: away,
          builder: (context, shown, child) => IgnorePointer(
            ignoring: !shown,
            child: AnimatedScale(
              scale: shown ? 1 : 0,
              duration: OrdoMotion.of(context, OrdoMotion.fast),
              curve: OrdoMotion.curve,
              child: child,
            ),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: OrdoShadows.raised,
            ),
            child: OrdoRoundButton(
              icon: OrdoIcons.expandMore,
              label: AppLocalizations.of(context).chatToBottom,
              onPressed: onBottom,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Место под фото автора слева: в группе видно, кто пишет.
class _WithAvatar extends StatelessWidget {
  const new({required this.message, required this.show, required this.child});

  /// `null` — чат на двоих или своё сообщение, фото не нужно.
  final ChatMessage? message;
  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 40,
          child: show
              ? Align(
                  alignment: Alignment.bottomLeft,
                  child: PersonAvatar(
                    message.senderName ?? '?',
                    path: message.senderAvatar,
                    size: 32,
                  ),
                )
              : null,
        ),
        Expanded(child: child),
      ],
    );
  }
}
