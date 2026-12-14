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
      ChatKind.group || ChatKind.floor => l10n.chatMembers(chat.membersCount),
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
    : ttl.inHours > 0
    ? l10n.chatTtlHours(ttl.inHours)
    : l10n.chatTtlMinutes(ttl.inMinutes);

String chatErrorText(AppLocalizations l10n, Object error) => switch (error) {
  ChatOffline() => l10n.chatErrorOffline,
  ChatNotAllowed() => l10n.chatErrorNotAllowed,
  ChatLookupTooOften() => l10n.chatLookupTooOften,
  ChatBroadcastTooOften() => l10n.chatBroadcastTooOften,
  _ => l10n.chatErrorOther,
};

/// Аватар чата: свой цвет у каждого, у покупателя без имени — сумка, у
/// инкогнито — ночной круг с месяцем в углу.
class ChatAvatar extends StatelessWidget {
  const new({
    required this.chat,
    required this.title,
    this.size = 40,
    this.online = false,
    this.ring = OrdoColors.surface,
    super.key,
  });

  final ChatSummary chat;
  final String title;
  final double size;

  /// Зелёная точка: человек сейчас в приложении.
  final bool online;

  /// Цвет под аватаром: им обведены точка и месяц.
  final Color ring;

  @override
  Widget build(BuildContext context) {
    // Покупатель без имени: букв нет, различаем цветом по чату.
    final unnamed = chat.kind == ChatKind.customer && chat.displayTitle == null;
    final badge = size * 0.36;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (chat.isIncognito)
          _circle(
            ChatPalette.moon.mineGradient,
            Text(
              OrdoAvatar.initials(title),
              style: OrdoTypography.label.copyWith(
                fontSize: size * 0.36,
                color: ChatPalette.moon.text,
              ),
            ),
          )
        else if (unnamed)
          _circle(
            OrdoGradients.avatar(OrdoAvatar.colorOf(chat.id)),
            Icon(
              OrdoIcons.shoppingBagOutlined,
              size: size * 0.5,
              color: OrdoColors.onGraphite,
            ),
          )
        else
          PersonAvatar(title, path: chat.photoPath, size: size),
        if (chat.isIncognito || online)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: chat.isIncognito ? badge + 4 : 14,
              height: chat.isIncognito ? badge + 4 : 14,
              decoration: BoxDecoration(
                color: chat.isIncognito
                    ? ChatPalette.moon.background
                    : OrdoColors.reactionDone,
                shape: BoxShape.circle,
                border: Border.all(color: ring, width: 2),
              ),
              child: chat.isIncognito
                  ? Icon(
                      OrdoIcons.darkMode,
                      size: badge * 0.62,
                      color: ChatPalette.moon.action,
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _circle(Gradient gradient, Widget child) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(gradient: gradient, shape: BoxShape.circle),
    child: ExcludeSemantics(child: child),
  );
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
