import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Название чата для людей: покупатель без имени — «Покупатель».
String chatTitle(AppLocalizations l10n, ChatSummary chat) =>
    chat.displayTitle ??
    switch (chat.kind) {
      ChatKind.customer => l10n.chatBuyer,
      ChatKind.group || ChatKind.floor => l10n.chatGroup,
      ChatKind.direct => l10n.chatNoName,
    };

/// Подпись под названием в шапке переписки.
String chatSubtitle(AppLocalizations l10n, ChatSummary chat) =>
    switch (chat.kind) {
      ChatKind.customer when chat.iAmBuyer => l10n.chatShopReplies,
      ChatKind.customer => l10n.chatFromMarket,
      ChatKind.group ||
      ChatKind.floor => l10n.chatMembers(chat.otherNames.length + 1),
      ChatKind.direct => l10n.chatColleague,
    };

/// Время в списке: сегодня — часы, вчера — «вчера», раньше — дата.
String chatTime(AppLocalizations l10n, DateTime at, DateTime now) {
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(now.year, now.month, now.day);
  return switch (today.difference(day).inDays) {
    0 => DateFormat.Hm('ru').format(at),
    1 => l10n.chatYesterday,
    _ => DateFormat('d MMM', 'ru').format(at),
  };
}

/// «24 ч», «7 дн»: срок жизни сообщений.
String chatTtlText(AppLocalizations l10n, Duration ttl) => ttl.inHours > 24
    ? l10n.chatTtlDays(ttl.inDays)
    : l10n.chatTtlHours(ttl.inHours);

String chatErrorText(AppLocalizations l10n, Object error) => switch (error) {
  ChatOffline() => l10n.chatErrorOffline,
  ChatNotAllowed() => l10n.chatErrorNotAllowed,
  ChatBroadcastTooOften() => l10n.chatBroadcastTooOften,
  _ => l10n.chatErrorOther,
};

/// Аватар чата: свой цвет у каждого, инкогнито серый, у покупателя без
/// имени — сумка.
class ChatAvatar extends StatelessWidget {
  const new({
    required this.chat,
    required this.title,
    this.size = 40,
    super.key,
  });

  final ChatSummary chat;
  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Покупатель без имени: букв нет, различаем цветом по чату.
    final unnamed = chat.kind == ChatKind.customer && chat.displayTitle == null;
    if (!unnamed && !chat.isIncognito) {
      return PersonAvatar(title, path: chat.photoPath, size: size);
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: OrdoGradients.avatar(
          chat.isIncognito ? OrdoColors.offline : OrdoAvatar.colorOf(chat.id),
        ),
        shape: BoxShape.circle,
      ),
      child: unnamed
          ? Icon(
              OrdoIcons.shoppingBagOutlined,
              size: size * 0.5,
              color: OrdoColors.onGraphite,
            )
          : ExcludeSemantics(
              child: Text(
                OrdoAvatar.initials(title),
                style: OrdoTypography.label.copyWith(
                  fontSize: size * 0.375,
                  color: OrdoColors.onGraphite,
                ),
              ),
            ),
    );
  }
}

/// «Назад» с подписью, куда вернёмся: как в остальных экранах F.
class ChatBackButton extends StatelessWidget {
  const new({required this.label, this.onPressed, super.key});

  final String label;

  /// `null` — обычное «назад».
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      icon: const Icon(OrdoIcons.chevronLeft),
      label: Text(label),
    ),
  );
}
