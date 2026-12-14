import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/incognito_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Имя автора для людей.
String chatAuthor(AppLocalizations l10n, ChatMessage message) => message.mine
    ? l10n.chatYouShort
    : message.fromBuyer
    ? l10n.chatBuyer
    : message.senderName ?? l10n.chatNoName;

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
          [
            if (message.edited) l10n.chatEdited,
            DateFormat.Hm('ru').format(message.createdAt),
          ].join(' '),
          style: OrdoTypography.chatTime.copyWith(color: palette.dim),
        ),
        if (message.mine) ...[
          const SizedBox(width: OrdoSpacing.xxs),
          AnimatedSwitcher(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            child: Icon(
              key: ValueKey((message.pending, read)),
              message.pending
                  ? OrdoIcons.schedule
                  : read
                  ? OrdoIcons.doneAll
                  : OrdoIcons.done,
              size: 15,
              color: read && !message.pending ? palette.action : palette.dim,
              semanticLabel: message.pending
                  ? l10n.chatPending
                  : read
                  ? l10n.chatRead
                  : l10n.chatSent,
            ),
          ),
        ],
        IncognitoRing(message: message, color: palette.dim),
      ],
    );
  }
}

/// Цитата: полоска, автор и строка текста. Касание ведёт к сообщению.
class ChatQuoteView extends StatelessWidget {
  const new({
    required this.author,
    required this.text,
    required this.palette,
    this.onTap,
    super.key,
  });

  final String author;
  final String text;
  final ChatPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.sm,
        OrdoSpacing.xs,
        OrdoSpacing.sm,
        OrdoSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.action.withValues(alpha: 0.08),
        borderRadius: OrdoRadii.smAll,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 3,
              decoration: BoxDecoration(
                color: palette.action,
                borderRadius: OrdoRadii.pillAll,
              ),
            ),
            const SizedBox(width: OrdoSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            ),
          ],
        ),
      ),
    ),
  );
}

/// Подпись посередине переписки: дата или «Новые сообщения».
class ChatPill extends StatelessWidget {
  const new(this.text, {required this.palette, super.key});

  final String text;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.only(
        top: OrdoSpacing.lg,
        bottom: OrdoSpacing.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.md,
        vertical: OrdoSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.bar.withValues(alpha: 0.86),
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Text(
        text,
        style: OrdoTypography.caption.copyWith(color: palette.dim),
      ),
    ),
  );
}

/// «Сегодня», «вчера» или «12 декабря».
String chatDayText(AppLocalizations l10n, DateTime day, DateTime now) {
  final passed = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
  return switch (passed) {
    0 => l10n.chatToday,
    1 => l10n.chatYesterday,
    _ => DateFormat('d MMMM', 'ru').format(day),
  };
}

/// Черта, с которой начинается непрочитанное.
class UnreadLine extends StatelessWidget {
  const new({required this.palette, super.key});

  final ChatPalette palette;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(height: 1, color: palette.action.withValues(alpha: 0.3)),
    );
    return Padding(
      padding: const EdgeInsets.only(top: OrdoSpacing.md),
      child: Row(
        children: [
          line,
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: OrdoSpacing.md,
              vertical: OrdoSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: palette.bar,
              borderRadius: OrdoRadii.pillAll,
            ),
            child: Text(
              AppLocalizations.of(context).chatNewMessages,
              style: OrdoTypography.caption.copyWith(color: palette.action),
            ),
          ),
          line,
        ],
      ),
    );
  }
}
