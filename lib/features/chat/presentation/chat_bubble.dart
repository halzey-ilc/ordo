import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_media.dart';
import 'package:ordo/features/chat/presentation/chat_meta.dart';
import 'package:ordo/features/chat/presentation/chat_reactions.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/features/chat/presentation/chat_text.dart';
import 'package:ordo/features/chat/presentation/circle_view.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Пузырь сообщения: свои справа в цвете темы, чужие слева.
///
/// Подряд идущие сообщения одного человека срастаются в столбик: имя у
/// первого, хвостик у последнего. Двойное касание — сердце, долгое — меню.
class ChatBubble extends StatelessWidget {
  const new({
    required this.message,
    required this.showName,
    this.skin = const ChatSkin(),
    this.read = false,
    this.first = true,
    this.last = true,
    this.onMenu,
    this.onReact,
    this.onQuote,
    super.key,
  });

  final ChatMessage message;
  final bool showName;
  final ChatSkin skin;

  /// Собеседник прочитал: две галочки.
  final bool read;

  /// Первое и последнее в столбике одного автора.
  final bool first;
  final bool last;
  final VoidCallback? onMenu;
  final ValueChanged<ChatReaction?>? onReact;

  /// Перейти к сообщению, на которое ответили.
  final ValueChanged<String>? onQuote;

  ChatPalette get _palette => skin.palette;

  TextStyle get _body => OrdoTypography.chatText.copyWith(
    fontSize: skin.textSize,
    color: _palette.text,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = message.mine;
    final gap = EdgeInsets.only(top: first ? OrdoSpacing.sm : OrdoSpacing.xxs);
    final align = mine ? Alignment.centerRight : Alignment.centerLeft;
    final react = onReact;
    final heart = react == null || message.deleted
        ? null
        : () {
            unawaited(HapticFeedback.lightImpact());
            react(
              message.myReaction == ChatReaction.heart
                  ? null
                  : ChatReaction.heart,
            );
          };
    Widget touch(Widget child) => GestureDetector(
      onDoubleTap: heart,
      onLongPress: onMenu == null
          ? null
          : () {
              unawaited(HapticFeedback.mediumImpact());
              onMenu!();
            },
      child: child,
    );
    // Кружок и крупные эмодзи висят на фоне без пузыря.
    final bare = switch (message) {
      ChatMessage(kind: MessageKind.video, :final file?) => CircleView(
        file: file,
        time: ChatMeta(
          message: message,
          palette: ChatPalette.onMedia,
          read: read,
        ),
      ),
      ChatMessage(kind: MessageKind.text, quote: null, deleted: false)
          when isJumboText(message.body) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(message.body.trim(), style: _body.copyWith(fontSize: 44)),
            MediaPill(
              child: ChatMeta(
                message: message,
                palette: ChatPalette.onMedia,
                read: read,
              ),
            ),
          ],
        ),
      _ => null,
    };
    if (bare != null) {
      return Align(
        alignment: align,
        child: Padding(
          padding: gap,
          child: touch(
            Column(
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [bare, ..._reactions],
            ),
          ),
        ),
      );
    }
    final media =
        message.kind == MessageKind.item && message.item != null ||
        message.kind == MessageKind.photo && message.file != null;
    final round = Radius.circular(skin.radius);
    const joint = Radius.circular(6);
    final top = first ? round : joint;
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: align,
        child: touch(
          Container(
            // Ширина списка, а не экрана: на планшете список может быть уже.
            constraints: BoxConstraints(
              maxWidth: media ? 260 : constraints.maxWidth * 0.82,
            ),
            margin: gap,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: mine ? null : _palette.other,
              gradient: mine ? _palette.mineGradient : null,
              borderRadius: BorderRadius.only(
                topLeft: mine ? round : top,
                topRight: mine ? top : round,
                bottomLeft: mine ? round : joint,
                bottomRight: mine ? joint : round,
              ),
            ),
            // По ширине текста, а не всей строки: время прижато вправо
            // внутри пузыря и не растягивает его.
            child: media
                ? _media(l10n)
                : IntrinsicWidth(
                    child: Padding(
                      padding: _padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showName) _author(l10n),
                          ..._card(l10n) ?? _text(l10n),
                          ..._reactions,
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  static const _padding = EdgeInsets.fromLTRB(
    OrdoSpacing.md + 1,
    OrdoSpacing.sm,
    OrdoSpacing.md,
    OrdoSpacing.sm - 1,
  );

  Widget get _meta => ChatMeta(message: message, palette: _palette, read: read);

  List<Widget> get _reactions => [
    if (message.reactions.isNotEmpty) ...[
      const SizedBox(height: OrdoSpacing.xs + 2),
      ReactionChips(message: message, palette: _palette, onReact: onReact),
    ],
  ];

  /// Голосовое, документ, счёт, паспорт. `null` — обычный текст: так
  /// показываем и вид, которого эта версия приложения ещё не знает.
  List<Widget>? _card(AppLocalizations l10n) {
    final body = switch (message) {
      ChatMessage(kind: MessageKind.voice, :final file?) => VoiceView(
        file: file,
        palette: _palette,
      ),
      ChatMessage(kind: MessageKind.file, :final file?) => FileView(
        file: file,
        palette: _palette,
      ),
      ChatMessage(kind: MessageKind.invoice, :final item?) => DocumentCard(
        icon: OrdoIcons.requestQuoteOutlined,
        label: l10n.chatInvoiceLabel,
        title: item.title,
        amount: item.price.format(),
        palette: _palette,
      ),
      ChatMessage(kind: MessageKind.passport, :final passport?) => DocumentCard(
        icon: OrdoIcons.verifiedUserOutlined,
        label: l10n.chatPassportLabel,
        title: passport.title,
        lines: ['IMEI ${passport.imei}', ...passport.lines],
        palette: _palette,
      ),
      _ => null,
    };
    if (body == null) return null;
    return [body, Align(alignment: Alignment.centerRight, child: _meta)];
  }

  Widget _author(AppLocalizations l10n) {
    final color = OrdoAvatar.colorOf(message.senderId);
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.xxs),
      child: Text(
        chatAuthor(l10n, message),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: OrdoTypography.footnote.copyWith(
          // На тёмной теме цвет автора осветляем, иначе имя не прочесть.
          color: _palette.dark ? Color.lerp(color, _palette.text, 0.55) : color,
          fontWeight: OrdoTypography.semibold,
        ),
      ),
    );
  }

  List<Widget> _text(AppLocalizations l10n) => [
    if (message.quote case final quote?) ...[
      ChatQuoteView(
        author: quote.mine
            ? l10n.chatYouShort
            : quote.senderName ?? l10n.chatBuyer,
        text: quote.body,
        palette: _palette,
        onTap: quote.messageId == null
            ? null
            : () => onQuote?.call(quote.messageId!),
      ),
      const SizedBox(height: OrdoSpacing.xs),
    ],
    // Время на последней строке, если помещается: пустое место в конце
    // текста держит под него ширину, иначе время уходит строкой ниже.
    Stack(
      children: [
        ChatText(
          text: message.body,
          mentions: message.mentions,
          action: _palette.action,
          style: message.deleted
              ? _body.copyWith(color: _palette.dim, fontStyle: FontStyle.italic)
              : _body,
          tail: WidgetSpan(
            child: SizedBox(
              width:
                  (message.mine ? 62 : 44) +
                  (message.edited ? 48 : 0) +
                  (message.expiresAt == null ? 0 : 16),
              height: 1,
            ),
          ),
        ),
        Positioned(right: 0, bottom: 0, child: _meta),
      ],
    ),
  ];

  Widget _media(AppLocalizations l10n) {
    final item = message.item;
    final caption = message.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showName)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.md,
              OrdoSpacing.sm,
              OrdoSpacing.md,
              OrdoSpacing.xs,
            ),
            child: _author(l10n),
          ),
        if (item != null)
          _ItemCover(item: item, palette: _palette)
        else if (message.file case final file?)
          StoredPhoto(path: file.path),
        Padding(
          padding: _padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item != null)
                Text(
                  item.title,
                  style: OrdoTypography.label.copyWith(color: _palette.text),
                )
              else if (caption != null)
                Text(caption, style: _body),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      item?.price.format() ?? '',
                      style: OrdoTypography.head.copyWith(
                        color: _palette.action,
                        fontWeight: OrdoTypography.bold,
                      ),
                    ),
                  ),
                  _meta,
                ],
              ),
              ..._reactions,
            ],
          ),
        ),
      ],
    );
  }
}

/// Верх карточки товара: фото магазина или рисованный телефон.
class _ItemCover extends StatelessWidget {
  const new({required this.item, required this.palette});

  final ChatItem item;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) => Container(
    height: 140,
    alignment: Alignment.center,
    decoration: BoxDecoration(gradient: palette.backdrop),
    child: switch (item.photoPath) {
      final path? => ProductPhoto(path: path, size: 116),
      null => PhoneArt.named(item.title, height: 116),
    },
  );
}
