import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/new_chat_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Сообщения» (F-20): клиенты из Market и коллеги в одном списке.
class ChatsScreen extends ConsumerStatefulWidget {
  const new({this.backLabel, this.canCreate = true, super.key});

  /// Куда ведёт «назад»: «Сегодня» у продавца, «Мои» у покупателя.
  final String? backLabel;

  /// Покупатель без магазина не создаёт чаты: он пишет магазину с витрины.
  final bool canCreate;

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  ChatFilter _filter = ChatFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chats = ref.watch(chatsProvider);
    final all = chats.value ?? const <ChatSummary>[];
    final visible = all.where(_filter.accepts).toList();
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.screen,
              ),
              sliver: SliverList.list(
                children: [
                  ChatBackButton(label: widget.backLabel ?? l10n.chatBack),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.chatTitle,
                          style: OrdoTypography.largeTitle,
                        ),
                      ),
                      if (widget.canCreate)
                        OrdoCircleButton(
                          icon: Icons.edit_outlined,
                          semanticLabel: l10n.chatNew,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const NewChatScreen(),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.canCreate) ...[
                    const SizedBox(height: OrdoSpacing.md),
                    Wrap(
                      spacing: OrdoSpacing.sm,
                      children: [
                        for (final filter in ChatFilter.values)
                          OrdoChip(
                            label: switch (filter) {
                              ChatFilter.all => l10n.chatFilterAll,
                              ChatFilter.clients => l10n.chatFilterClients,
                              ChatFilter.team => l10n.chatFilterTeam,
                            },
                            selected: filter == _filter,
                            count: all
                                .where(filter.accepts)
                                .fold<int>(0, (sum, c) => sum + c.unread),
                            onSelected: (_) => setState(() => _filter = filter),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: OrdoSpacing.md),
                ],
              ),
            ),
            if (chats.isLoading && all.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: OrdoEmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: l10n.chatEmpty,
                  message: widget.canCreate
                      ? l10n.chatEmptyHint
                      : l10n.chatEmptyBuyerHint,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.screen,
                ),
                sliver: SliverToBoxAdapter(
                  child: OrdoGroup(
                    margin: EdgeInsets.zero,
                    children: [
                      for (final chat in visible)
                        _ChatRow(chat: chat, now: now),
                    ],
                  ),
                ),
              ),
            if (widget.canCreate)
              SliverPadding(
                padding: const EdgeInsets.all(OrdoSpacing.screen),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.chatClientsNote,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const new({required this.chat, required this.now});

  final ChatSummary chat;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = chatTitle(l10n, chat);
    final last = chat.lastMessage;
    final at = chat.activityAt;
    return OrdoRow(
      leading: ChatAvatar(chat: chat, title: title),
      title: title,
      emphasized: chat.unread > 0,
      subtitle: last == null
          ? chatSubtitle(l10n, chat)
          : chat.lastFromMe
          ? l10n.chatYou(_preview(last))
          : _preview(last),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (at != null)
            Text(
              chatTime(l10n, at, now),
              style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
            ),
          const SizedBox(height: OrdoSpacing.xxs),
          if (chat.unread > 0)
            OrdoCounter(chat.unread, accent: true)
          else if (chat.isClient)
            OrdoBadge(l10n.chatMarketBadge, tone: OrdoBadgeTone.accent),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(chatId: chat.id, fallbackTitle: title),
        ),
      ),
    );
  }
}

/// Превью в одну строку: строка списка не должна расти от длинного текста.
String _preview(String text) {
  final line = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.length <= 60 ? line : '${line.substring(0, 59)}…';
}
