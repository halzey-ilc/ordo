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

/// Вкладки списка с подчёркиванием и счётчиками непрочитанного.
class ChatTabs extends StatelessWidget {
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
        children: [
          for (final filter in ChatFilter.values)
            Semantics(
              button: true,
              selected: filter == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(filter),
                child: Padding(
                  padding: const EdgeInsets.only(right: OrdoSpacing.xlg),
                  child: _Underlined(
                    on: filter == selected,
                    child: Row(
                      children: [
                        Text(
                          switch (filter) {
                            ChatFilter.all => l10n.chatTabAll,
                            ChatFilter.direct => l10n.chatTabDirect,
                            ChatFilter.groups => l10n.chatTabGroups,
                            ChatFilter.clients => l10n.chatTabClients,
                            ChatFilter.incognito => l10n.chatTabIncognito,
                          },
                          style: OrdoTypography.label.copyWith(
                            color: filter == selected
                                ? OrdoColors.primary
                                : OrdoColors.muted,
                          ),
                        ),
                        if ((unread[filter] ?? 0) > 0) ...[
                          const SizedBox(width: OrdoSpacing.xs),
                          OrdoCounter(
                            unread[filter]!,
                            calm: filter == selected,
                            quiet: filter != selected,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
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
        if (r.status == 'open' && r.myPrice == null) r,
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

/// Строка чата: аватар, название, две строки последнего сообщения.
class ChatRow extends StatelessWidget {
  const new({
    required this.chat,
    required this.now,
    this.selected,
    this.onSelect,
    this.onLongPress,
    super.key,
  });

  final ChatSummary chat;
  final DateTime now;

  /// Отмечен ли в режиме «Изм.»; `null` — обычный список.
  final bool? selected;
  final VoidCallback? onSelect;

  /// Отметить чат, не нажимая «Изм.».
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = chatTitle(l10n, chat);
    final last = chat.lastMessage;
    final at = chat.activityAt;
    final muted = OrdoTypography.subhead.copyWith(color: OrdoColors.muted);
    final line = last?.replaceAll(RegExp(r'\s+'), ' ').trim();
    final read = at != null && chat.readAt(at);
    final row = Pressable(
      onPressed: selected != null
          ? onSelect
          : () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ChatScreen(chatId: chat.id, fallbackTitle: title),
              ),
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.lg,
          vertical: OrdoSpacing.md - 2,
        ),
        child: Row(
          children: [
            AnimatedSize(
              duration: OrdoMotion.of(context, OrdoMotion.base),
              curve: OrdoMotion.curve,
              child: selected == null
                  ? const SizedBox(height: 26)
                  : Padding(
                      padding: const EdgeInsets.only(right: OrdoSpacing.md),
                      child: RoundCheck(on: selected!),
                    ),
            ),
            ChatAvatar(chat: chat, title: title, size: 52),
            const SizedBox(width: OrdoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (chat.kind == ChatKind.group ||
                                chat.kind == ChatKind.floor) ...[
                              const Icon(
                                OrdoIcons.groupsOutlined,
                                size: 18,
                                color: OrdoColors.muted,
                              ),
                              const SizedBox(width: OrdoSpacing.xs),
                            ],
                            if (chat.isIncognito) ...[
                              const Icon(
                                OrdoIcons.lockOutline,
                                size: 16,
                                color: OrdoColors.success,
                              ),
                              const SizedBox(width: OrdoSpacing.xs),
                            ],
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrdoTypography.head.copyWith(
                                  color: chat.isIncognito
                                      ? OrdoColors.success
                                      : null,
                                ),
                              ),
                            ),
                            if (chat.isClient) ...[
                              const SizedBox(width: OrdoSpacing.xs),
                              OrdoBadge(
                                l10n.chatMarketBadge,
                                tone: OrdoBadgeTone.success,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: OrdoSpacing.sm),
                      if (chat.lastFromMe && line != null) ...[
                        Icon(
                          read ? OrdoIcons.doneAll : OrdoIcons.done,
                          size: 16,
                          color: read ? OrdoColors.primary : OrdoColors.muted,
                          semanticLabel: read ? l10n.chatRead : l10n.chatSent,
                        ),
                        const SizedBox(width: OrdoSpacing.xxs),
                      ],
                      if (at != null)
                        Text(
                          chatTime(l10n, at, now),
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _Preview(chat: chat, line: line, style: muted),
                      ),
                      if (chat.unread > 0) ...[
                        const SizedBox(width: OrdoSpacing.sm),
                        OrdoCounter(chat.unread, calm: true),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return ColoredBox(
      color: OrdoColors.surface,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Column(
          children: [
            row,
            // Черта от текста, а не от края: аватары стоят столбцом.
            const Divider(
              height: 0.5,
              indent: 52 + OrdoSpacing.lg + OrdoSpacing.md,
            ),
          ],
        ),
      ),
    );
  }
}

/// Две строки последнего сообщения. В группе впереди имя автора, текст
/// инкогнито в списке не показываем.
class _Preview extends StatelessWidget {
  const new({required this.chat, required this.line, required this.style});

  final ChatSummary chat;
  final String? line;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final line = this.line;
    final group = chat.kind == ChatKind.group || chat.kind == ChatKind.floor;
    final (author, text) = switch ((chat.ttl, line)) {
      (final ttl?, _) => (
        null,
        l10n.chatIncognitoPreview(chatTtlText(l10n, ttl)),
      ),
      (_, null) => (null, chatSubtitle(l10n, chat)),
      (_, final line?) when chat.lastFromMe => (null, l10n.chatYou(line)),
      (_, final line?) => (group ? chat.lastSenderName : null, line),
    };
    return Text.rich(
      TextSpan(
        children: [
          if (author != null)
            TextSpan(
              text: '$author: ',
              style: const TextStyle(color: OrdoColors.graphite),
            ),
          TextSpan(text: text),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

/// Подпись вкладки и полоска под ней: растёт из середины.
class _Underlined extends StatelessWidget {
  const new({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      child,
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: AnimatedScale(
          scale: on ? 1 : 0,
          duration: OrdoMotion.of(context, OrdoMotion.base),
          curve: OrdoMotion.curve,
          child: Container(
            height: 3,
            decoration: const BoxDecoration(
              color: OrdoColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
            ),
          ),
        ),
      ),
    ],
  );
}
