import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/contact_list.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Какие чаты показать: капсулы со счётчиками непрочитанного.
class ChatFilters extends StatelessWidget {
  const new({
    required this.selected,
    required this.unread,
    required this.onSelected,
    super.key,
  });

  final ChatFilter selected;
  final Map<ChatFilter, int> unread;
  final ValueChanged<ChatFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: OrdoSizes.minTouchTarget,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
        children: [
          for (final filter in ChatFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: OrdoSpacing.sm),
              child: OrdoChip(
                label: switch (filter) {
                  ChatFilter.all => l10n.chatTabAll,
                  ChatFilter.direct => l10n.chatTabDirect,
                  ChatFilter.groups => l10n.chatTabGroups,
                  ChatFilter.clients => l10n.chatTabClients,
                  ChatFilter.incognito => l10n.chatTabIncognito,
                },
                count: switch (unread[filter] ?? 0) {
                  0 => null,
                  final n => n,
                },
                selected: filter == selected,
                onSelected: (_) => onSelected(filter),
              ),
            ),
        ],
      ),
    );
  }
}

/// «Торг» над чатами: тёмный круг табло, как в самом Торге.
class ChatTorgRow extends ConsumerWidget {
  const new({required this.onTap, super.key});

  final VoidCallback onTap;

  /// «2 покупателя ждут цену: iPhone 15 Pro 256 до 95 000 сом».
  String _waiting(AppLocalizations l10n, List<ShopRequest> waiting) {
    final first = waiting.first;
    final what = first.model ?? first.text;
    final price = first.target;
    final text = price == null ? what : l10n.chatTorgUpTo(what, price.format());
    return '${l10n.chatTorgWaiting(waiting.length)}: $text';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(currentLocationProvider);
    // Нет связи или маркет выключен — строка просто ведёт в Торг.
    final requests = place == null
        ? const <ShopRequest>[]
        : ref.watch(shopRequestsProvider(place.orgId)).value ??
              const <ShopRequest>[];
    final waiting = [
      for (final r in requests)
        if (r.status == 'open' && (r.myPrice == null || r.countered)) r,
    ];
    final first = waiting.firstOrNull;
    return OrdoRow(
      leading: const DecoratedBox(
        decoration: BoxDecoration(
          color: OrdoColors.torgBackground,
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(
          dimension: 52,
          child: Icon(OrdoIcons.showChart, color: OrdoColors.torgSignal),
        ),
      ),
      title: l10n.chatTorg,
      subtitle: first == null ? l10n.chatTorgHint : _waiting(l10n, waiting),
      trailing: first == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chatTime(l10n, first.createdAt.toLocal(), DateTime.now()),
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.warning,
                  ),
                ),
                OrdoCounter(waiting.length, accent: true),
              ],
            ),
      emphasized: true,
      onTap: onTap,
    );
  }
}

/// Строка чата: аватар, название, последнее сообщение или черновик.
class ChatRow extends StatelessWidget {
  const new({
    required this.chat,
    required this.now,
    this.draft,
    this.online = false,
    this.selected,
    this.onSelect,
    this.onLongPress,
    super.key,
  });

  final ChatSummary chat;
  final DateTime now;

  /// Недописанное сообщение: важнее последнего, его легко забыть.
  final String? draft;
  final bool online;

  /// Отмечен ли, когда выбирают несколько; `null` — обычный список.
  final bool? selected;
  final VoidCallback? onSelect;
  final VoidCallback? onLongPress;

  static const double _avatar = 54;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = chatTitle(l10n, chat);
    final at = chat.activityAt;
    final line = chat.lastMessage?.replaceAll(RegExp(r'\s+'), ' ').trim();
    final read = at != null && chat.readAt(at);
    final fresh = chat.unread > 0 && !chat.muted;
    return Pressable(
      onPressed: selected != null
          ? onSelect
          : () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ChatScreen(chatId: chat.id, fallbackTitle: title),
              ),
            ),
      child: GestureDetector(
        onLongPress: onLongPress,
        child: ColoredBox(
          color: OrdoColors.background,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OrdoSpacing.screen,
              vertical: OrdoSpacing.md - 2,
            ),
            child: Row(
              children: [
                OrdoAnimatedSize(
                  child: selected == null
                      ? const SizedBox(height: 26)
                      : Padding(
                          padding: const EdgeInsets.only(right: OrdoSpacing.md),
                          child: RoundCheck(on: selected!),
                        ),
                ),
                ChatAvatar(
                  chat: chat,
                  title: title,
                  size: _avatar,
                  online: online,
                  ring: OrdoColors.background,
                ),
                const SizedBox(width: OrdoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: OrdoSpacing.xxs,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _Title(chat: chat, title: title),
                          ),
                          const SizedBox(width: OrdoSpacing.sm),
                          if (chat.lastFromMe &&
                              line != null &&
                              draft == null) ...[
                            Icon(
                              read ? OrdoIcons.doneAll : OrdoIcons.done,
                              size: 16,
                              color: read
                                  ? OrdoColors.primary
                                  : OrdoColors.muted,
                              semanticLabel: read
                                  ? l10n.chatRead
                                  : l10n.chatSent,
                            ),
                            const SizedBox(width: OrdoSpacing.xxs),
                          ],
                          if (at != null)
                            Text(
                              chatTime(l10n, at, now),
                              style: OrdoTypography.footnote.copyWith(
                                color: fresh
                                    ? OrdoColors.primary
                                    : OrdoColors.muted,
                                fontWeight: fresh
                                    ? OrdoTypography.semibold
                                    : null,
                              ),
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _Preview(
                              chat: chat,
                              line: line,
                              draft: draft,
                              fresh: fresh,
                            ),
                          ),
                          ..._marks(l10n),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _marks(AppLocalizations l10n) => [
    if (chat.mentioned)
      Padding(
        padding: const EdgeInsets.only(left: OrdoSpacing.sm),
        child: Semantics(
          label: l10n.chatMentioned,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: OrdoColors.accent,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              OrdoIcons.alternateEmail,
              size: 14,
              color: OrdoColors.graphite,
            ),
          ),
        ),
      ),
    if (chat.unread > 0)
      Padding(
        padding: const EdgeInsets.only(left: OrdoSpacing.sm),
        child: OrdoCounter(chat.unread, calm: !chat.muted, quiet: chat.muted),
      )
    else if (chat.pinnedAt != null)
      Padding(
        padding: const EdgeInsets.only(left: OrdoSpacing.sm),
        child: Icon(
          OrdoIcons.pushPinOutlined,
          size: 18,
          color: OrdoColors.muted,
          semanticLabel: l10n.chatPinned,
        ),
      ),
  ];
}

/// Название и мелкие знаки рядом: Маркет, «без звука».
class _Title extends StatelessWidget {
  const new({required this.chat, required this.title});

  final ChatSummary chat;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OrdoTypography.head,
          ),
        ),
        if (chat.isClient) ...[
          const SizedBox(width: OrdoSpacing.xs + 2),
          OrdoBadge(l10n.chatMarketBadge, tone: OrdoBadgeTone.success),
        ],
        if (chat.muted) ...[
          const SizedBox(width: OrdoSpacing.xs),
          Icon(
            OrdoIcons.notificationsOffOutlined,
            size: 16,
            color: OrdoColors.muted,
            semanticLabel: l10n.chatMuted,
          ),
        ],
      ],
    );
  }
}

/// Строка последнего сообщения. В группе впереди имя автора, текст
/// инкогнито в списке не показываем.
class _Preview extends StatelessWidget {
  const new({
    required this.chat,
    required this.line,
    required this.draft,
    required this.fresh,
  });

  final ChatSummary chat;
  final String? line;
  final String? draft;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (author, text) = switch ((chat.ttl, draft, line)) {
      (final ttl?, _, _) => (
        null,
        l10n.chatIncognitoPreview(chatTtlText(l10n, ttl)),
      ),
      (_, final draft?, _) => (l10n.chatDraft, draft),
      (_, _, null) => (null, chatSubtitle(l10n, chat)),
      (_, _, final line?) when chat.lastFromMe => (null, l10n.chatYou(line)),
      (_, _, final line?) => (chat.isGroup ? chat.lastSenderName : null, line),
    };
    final drafting = draft != null && !chat.isIncognito;
    return Text.rich(
      TextSpan(
        children: [
          if (author != null)
            TextSpan(
              text: '$author: ',
              style: TextStyle(
                color: drafting ? OrdoColors.danger : OrdoColors.graphite,
              ),
            ),
          TextSpan(text: text.replaceAll(RegExp(r'\s+'), ' ')),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: OrdoTypography.subhead.copyWith(
        color: fresh ? OrdoColors.graphite : OrdoColors.muted,
      ),
    );
  }
}
