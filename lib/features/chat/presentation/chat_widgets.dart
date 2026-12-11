import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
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

String chatErrorText(AppLocalizations l10n, Object error) => switch (error) {
  ChatOffline() => l10n.chatErrorOffline,
  ChatNotAllowed() => l10n.chatErrorNotAllowed,
  _ => l10n.chatErrorOther,
};

/// Аватар чата: инициалы, у группы — значок людей, у покупателя — сумка.
class ChatAvatar extends StatelessWidget {
  const new({required this.chat, required this.title, super.key});

  final ChatSummary chat;
  final String title;

  @override
  Widget build(BuildContext context) => switch (chat.kind) {
    ChatKind.group => const OrdoIconTile(Icons.groups_outlined),
    ChatKind.floor => const OrdoIconTile(Icons.storefront_outlined),
    ChatKind.customer when chat.displayTitle == null => const OrdoIconTile(
      Icons.shopping_bag_outlined,
      color: OrdoColors.accent,
      iconColor: OrdoColors.graphite,
    ),
    _ => OrdoAvatar(title),
  };
}

/// «Назад» с подписью, куда вернёмся: как в остальных экранах F.
class ChatBackButton extends StatelessWidget {
  const new({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.chevron_left),
      label: Text(label),
    ),
  );
}
