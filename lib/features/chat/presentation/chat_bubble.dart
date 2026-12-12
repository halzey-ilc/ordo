import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_media.dart';
import 'package:ordo/features/chat/presentation/chat_palette.dart';
import 'package:ordo/features/chat/presentation/circle_view.dart';
import 'package:ordo/features/chat/presentation/incognito_widgets.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Имя автора для людей.
String chatAuthor(AppLocalizations l10n, ChatMessage message) => message.mine
    ? l10n.chatYouShort
    : message.fromBuyer
    ? l10n.chatBuyer
    : message.senderName ?? l10n.chatNoName;

/// Пузырь сообщения: свои справа зелёные, чужие слева белые. Долгое
/// нажатие — ответить или скопировать.
class ChatBubble extends StatelessWidget {
  const new({
    required this.message,
    required this.showName,
    this.palette = ChatPalette.light,
    this.read = false,
    this.onMenu,
    super.key,
  });

  final ChatMessage message;
  final bool showName;
  final ChatPalette palette;

  /// Собеседник прочитал: две галочки.
  final bool read;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = message.mine;
    const radius = Radius.circular(OrdoRadii.lg);
    const tail = Radius.circular(OrdoRadii.sm / 2);
    // Кружок висит на фоне без пузыря.
    if (message.file case final file? when message.kind == MessageKind.video) {
      return Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(top: OrdoSpacing.xs),
          child: CircleView(
            file: file,
            time: ChatMeta(
              message: message,
              palette: ChatPalette.onMedia,
              read: read,
            ),
          ),
        ),
      );
    }
    final media =
        message.kind == MessageKind.item && message.item != null ||
        message.kind == MessageKind.photo && message.file != null;
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          onLongPress: onMenu,
          child: Container(
            // Ширина списка, а не экрана: на планшете список может быть уже.
            constraints: BoxConstraints(
              maxWidth: media ? 240 : constraints.maxWidth * 0.8,
            ),
            margin: const EdgeInsets.only(top: OrdoSpacing.xs),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: mine ? palette.mine : palette.other,
              // Хвостик со стороны автора, как в привычных мессенджерах.
              borderRadius: BorderRadius.only(
                topLeft: radius,
                topRight: radius,
                bottomLeft: mine ? radius : tail,
                bottomRight: mine ? tail : radius,
              ),
            ),
            // По ширине текста, а не всей строки: время прижато вправо
            // внутри пузыря и не растягивает его.
            child: media
                ? _media(l10n)
                : IntrinsicWidth(
                    child: Padding(
                      padding: _padding,
                      child: _card(l10n) ?? _text(l10n),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  static const _padding = EdgeInsets.fromLTRB(
    OrdoSpacing.md,
    OrdoSpacing.sm,
    OrdoSpacing.md,
    OrdoSpacing.xs + 2,
  );

  Widget get _meta => ChatMeta(message: message, palette: palette, read: read);

  /// Голосовое, документ, счёт, паспорт. `null` — обычный текст: так
  /// показываем и вид, которого эта версия приложения ещё не знает.
  Widget? _card(AppLocalizations l10n) {
    final body = switch (message) {
      ChatMessage(kind: MessageKind.voice, :final file?) => VoiceView(
        file: file,
        palette: palette,
      ),
      ChatMessage(kind: MessageKind.file, :final file?) => FileView(
        file: file,
        palette: palette,
      ),
      ChatMessage(kind: MessageKind.invoice, :final item?) => DocumentCard(
        icon: OrdoIcons.requestQuoteOutlined,
        label: l10n.chatInvoiceLabel,
        title: item.title,
        amount: item.price.format(),
        palette: palette,
      ),
      ChatMessage(kind: MessageKind.passport, :final passport?) => DocumentCard(
        icon: OrdoIcons.verifiedUserOutlined,
        label: l10n.chatPassportLabel,
        title: passport.title,
        lines: ['IMEI ${passport.imei}', ...passport.lines],
        palette: palette,
      ),
      _ => null,
    };
    if (body == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showName) _author(l10n),
        body,
        Align(alignment: Alignment.centerRight, child: _meta),
      ],
    );
  }

  Widget _author(AppLocalizations l10n) => Text(
    chatAuthor(l10n, message),
    style: OrdoTypography.footnote.copyWith(
      color: OrdoAvatar.colorOf(message.senderId),
      fontWeight: OrdoTypography.semibold,
    ),
  );

  Widget _text(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (showName) _author(l10n),
      if (message.quote case final quote?) ...[
        ChatQuoteView(
          author: quote.mine
              ? l10n.chatYouShort
              : quote.senderName ?? l10n.chatBuyer,
          text: quote.body,
          palette: palette,
        ),
        const SizedBox(height: OrdoSpacing.xs),
      ],
      // Время на последней строке, если помещается: пустое место в конце
      // текста держит под него ширину, иначе время уходит строкой ниже.
      Stack(
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: message.body),
                WidgetSpan(
                  child: SizedBox(
                    width:
                        (message.mine ? 68 : 48) +
                        (message.expiresAt == null ? 0 : 16),
                    height: 1,
                  ),
                ),
              ],
            ),
            style: OrdoTypography.callout.copyWith(color: palette.text),
          ),
          Positioned(right: 0, bottom: 0, child: _meta),
        ],
      ),
    ],
  );

  Widget _media(AppLocalizations l10n) {
    final item = message.item;
    final caption = message.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item != null)
          _ItemCover(item: item)
        else if (message.file case final file?)
          StoredPhoto(path: file.path),
        Padding(
          padding: _padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item != null)
                Text(item.title, style: OrdoTypography.label)
              else if (caption != null)
                Text(caption, style: OrdoTypography.callout),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      item?.price.format() ?? '',
                      style: OrdoTypography.label.copyWith(
                        color: OrdoColors.primary,
                        fontWeight: OrdoTypography.bold,
                      ),
                    ),
                  ),
                  _meta,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Время и галочки. Часы — сообщение ждёт связи.
class ChatMeta extends StatelessWidget {
  const new({
    required this.message,
    required this.palette,
    required this.read,
    super.key,
  });

  final ChatMessage message;
  final ChatPalette palette;
  final bool read;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat.Hm('ru').format(message.createdAt),
          style: OrdoTypography.caption.copyWith(color: palette.dim),
        ),
        if (message.mine) ...[
          const SizedBox(width: OrdoSpacing.xxs),
          Icon(
            message.pending
                ? OrdoIcons.schedule
                : read
                ? OrdoIcons.doneAll
                : OrdoIcons.done,
            size: 16,
            color: read && !message.pending ? palette.action : palette.dim,
            semanticLabel: message.pending
                ? l10n.chatPending
                : read
                ? l10n.chatRead
                : l10n.chatSent,
          ),
        ],
        IncognitoRing(message: message, color: palette.dim),
      ],
    );
  }
}

/// Цитата: полоска, автор и строка текста.
class ChatQuoteView extends StatelessWidget {
  const new({
    required this.author,
    required this.text,
    required this.palette,
    super.key,
  });

  final String author;
  final String text;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(left: OrdoSpacing.sm),
    decoration: BoxDecoration(
      border: Border(left: BorderSide(color: palette.action, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          author,
          style: OrdoTypography.footnote.copyWith(
            color: palette.action,
            fontWeight: OrdoTypography.semibold,
          ),
        ),
        Text(
          text.replaceAll(RegExp(r'\s+'), ' '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OrdoTypography.footnote.copyWith(color: palette.dim),
        ),
      ],
    ),
  );
}

/// Верх карточки товара: фото магазина или рисованный телефон.
class _ItemCover extends StatelessWidget {
  const new({required this.item});

  final ChatItem item;

  @override
  Widget build(BuildContext context) => Container(
    height: 132,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [OrdoColors.offlineContainer, OrdoColors.surfaceSunken],
      ),
    ),
    child: switch (item.photoPath) {
      final path? => ProductPhoto(path: path, size: 112),
      null => PhoneArt.named(item.title, height: 112),
    },
  );
}

/// Дата между сообщениями разных дней.
class ChatDay extends StatelessWidget {
  const new(this.day, {super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final passed = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: OrdoSpacing.md),
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.md,
          vertical: OrdoSpacing.xs,
        ),
        decoration: const BoxDecoration(
          color: OrdoColors.offline,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Text(
          switch (passed) {
            0 => l10n.chatToday,
            1 => l10n.chatYesterday,
            _ => DateFormat('d MMMM', 'ru').format(day),
          },
          style: OrdoTypography.caption.copyWith(color: OrdoColors.onGraphite),
        ),
      ),
    );
  }
}
