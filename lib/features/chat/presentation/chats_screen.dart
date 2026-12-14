import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_look_screen.dart';
import 'package:ordo/features/chat/presentation/chat_look_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_presence.dart';
import 'package:ordo/features/chat/presentation/chat_row.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/new_chat_screen.dart';
import 'package:ordo/features/chat/presentation/swipe_actions.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _ChatAction { pin, mute, read, hide, select }

/// «Сообщения» (F-20): клиенты из Market и коллеги в одном списке.
class ChatsScreen extends ConsumerStatefulWidget {
  const new({
    this.backLabel,
    this.buyer = false,
    this.isTab = false,
    this.onTorg,
    super.key,
  });

  /// Открыт вкладкой: «назад» некуда, снизу нужен запас под панель.
  final bool isTab;

  /// Запросы Торга: строка над чатами. `null` — строки нет.
  final VoidCallback? onTorg;

  /// Куда ведёт «назад»: «Сегодня» у продавца, «Мои» у покупателя.
  final String? backLabel;

  /// Открыт в Маркете: деления на клиентов и команду там нет.
  final bool buyer;

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  ChatFilter _filter = ChatFilter.all;
  String _query = '';

  /// Отмеченные, когда выбирают несколько; `null` — обычный список.
  Set<String>? _picked;

  Future<void> _apply(
    Future<void> Function(ChatRepository chats, String id) action,
  ) async {
    final ids = _picked ?? const <String>{};
    setState(() => _picked = null);
    final chats = ref.read(chatRepositoryProvider);
    for (final id in ids) {
      await action(chats, id);
    }
  }

  Future<void> _hide(ChatRepository chats, String id) async {
    await chats.markRead(id);
    await chats.hide(id);
  }

  Future<void> _menu(ChatSummary chat) async {
    final l10n = AppLocalizations.of(context);
    final chats = ref.read(chatRepositoryProvider);
    unawaited(HapticFeedback.mediumImpact());
    final action = await showOrdoMenu<_ChatAction>(
      context,
      title: chatTitle(l10n, chat),
      items: [
        OrdoMenuItem(
          value: _ChatAction.pin,
          icon: OrdoIcons.pushPinOutlined,
          title: chat.pinnedAt == null ? l10n.chatPin : l10n.chatUnpin,
        ),
        OrdoMenuItem(
          value: _ChatAction.mute,
          icon: chat.muted
              ? OrdoIcons.notificationsOutlined
              : OrdoIcons.notificationsOffOutlined,
          title: chat.muted ? l10n.chatUnmute : l10n.chatMute,
          subtitle: chat.muted ? null : l10n.chatMuteHint,
        ),
        if (chat.unread > 0)
          OrdoMenuItem(
            value: _ChatAction.read,
            icon: OrdoIcons.doneAll,
            title: l10n.chatEditRead,
          ),
        OrdoMenuItem(
          value: _ChatAction.hide,
          icon: OrdoIcons.archiveOutlined,
          title: l10n.chatEditHide,
          subtitle: l10n.chatEditHint,
        ),
        OrdoMenuItem(
          value: _ChatAction.select,
          icon: OrdoIcons.checkCircle,
          title: l10n.chatSelectMany,
        ),
      ],
    );
    switch (action) {
      case null:
        return;
      case _ChatAction.pin:
        await chats.setPinned(chat.id, value: chat.pinnedAt == null);
      case _ChatAction.mute:
        await chats.setMuted(chat.id, value: !chat.muted);
      case _ChatAction.read:
        await chats.markRead(chat.id);
      case _ChatAction.hide:
        await _hide(chats, chat.id);
      case _ChatAction.select:
        if (mounted) setState(() => _picked = {chat.id});
    }
  }

  Widget _row(
    ChatSummary chat,
    DateTime now,
    Map<String, String> drafts,
    Map<String, DateTime> seen,
  ) {
    final picked = _picked;
    final chats = ref.read(chatRepositoryProvider);
    final row = ChatRow(
      chat: chat,
      now: now,
      draft: drafts[chat.id],
      online: isOnline(seen[chat.otherUserId], now),
      selected: picked?.contains(chat.id),
      onSelect: () => setState(() {
        if (!picked!.remove(chat.id)) picked.add(chat.id);
      }),
      onLongPress: picked == null ? () => unawaited(_menu(chat)) : null,
    );
    if (picked != null) return KeyedSubtree(key: ValueKey(chat.id), child: row);
    return SwipeChat(
      key: ValueKey(chat.id),
      onRead: chat.unread > 0 ? () => chats.markRead(chat.id) : null,
      onHide: () => _hide(chats, chat.id),
      child: row,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chats = ref.watch(chatsProvider);
    final all = chats.value ?? const <ChatSummary>[];
    final query = _query.trim();
    final visible = [
      for (final chat in all)
        // Скрытый чат находится поиском, а в список вернётся с сообщением.
        if ((!chat.isHidden || query.isNotEmpty) &&
            _filter.accepts(chat) &&
            (query.isEmpty || chatMatches(chat, chatTitle(l10n, chat), query)))
          chat,
    ];
    final showTorg =
        widget.onTorg != null && query.isEmpty && _filter == ChatFilter.all;
    final now = DateTime.now();
    final picked = _picked;
    final drafts = ref.watch(chatDraftsProvider);
    final seen =
        ref
            .watch(
              chatPresenceProvider(
                // По порядку id, а не чатов: иначе каждое сообщение
                // переставляло бы список и начинало новый опрос.
                ([
                  for (final c in all)
                    if (!c.isIncognito && !c.isHidden) ?c.otherUserId,
                ]..sort()).join(','),
              ),
            )
            .value ??
        const <String, DateTime>{};
    return Scaffold(
      bottomNavigationBar: picked == null
          ? null
          : _EditBar(
              enabled: picked.isNotEmpty,
              onRead: () => _apply((chats, id) => chats.markRead(id)),
              onHide: () => _apply(_hide),
            ),
      body: SafeArea(
        bottom: !widget.isTab,
        child: CustomScrollView(
          slivers: [
            SliverList.list(
              children: [
                if (picked != null)
                  _PickedBar(
                    count: picked.length,
                    onDone: () => setState(() => _picked = null),
                  )
                else
                  _TitleBar(
                    backLabel: widget.isTab
                        ? null
                        : widget.backLabel ?? l10n.chatBack,
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OrdoSpacing.screen,
                    OrdoSpacing.xs,
                    OrdoSpacing.screen,
                    OrdoSpacing.md,
                  ),
                  child: OrdoSearchField(
                    hint: l10n.chatSearch,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                if (!widget.buyer)
                  ChatFilters(
                    selected: _filter,
                    unread: {
                      for (final filter in ChatFilter.values)
                        filter: totalUnread(all.where(filter.accepts)),
                    },
                    onSelected: (f) => setState(() => _filter = f),
                  ),
                const SizedBox(height: OrdoSpacing.sm),
              ],
            ),
            if (showTorg)
              SliverToBoxAdapter(child: ChatTorgRow(onTap: widget.onTorg!)),
            if (chats.isLoading && all.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: OrdoEmptyState(
                  icon: OrdoIcons.chatBubbleOutline,
                  title: query.isEmpty ? l10n.chatEmpty : l10n.chatNothingFound,
                  message: query.isNotEmpty
                      ? null
                      : widget.buyer
                      ? l10n.chatEmptyBuyerHint
                      : l10n.chatEmptyHint,
                ),
              )
            else
              TweenAnimationBuilder<double>(
                // Вкладка сменилась — список мягко проявляется.
                key: ValueKey(_filter),
                tween: Tween(begin: 0, end: 1),
                duration: OrdoMotion.of(context, OrdoMotion.base),
                curve: OrdoMotion.curve,
                builder: (_, value, child) =>
                    SliverOpacity(opacity: value, sliver: child),
                child: SliverList.builder(
                  itemCount: visible.length,
                  findChildIndexCallback: (key) {
                    final id = (key as ValueKey<String>).value;
                    final at = visible.indexWhere((c) => c.id == id);
                    return at < 0 ? null : at;
                  },
                  itemBuilder: (context, i) =>
                      _row(visible[i], now, drafts, seen),
                ),
              ),
            if (!widget.buyer)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  OrdoSpacing.screen,
                  OrdoSpacing.lg,
                  OrdoSpacing.screen,
                  widget.isTab ? OrdoSpacing.tabBarClearance : OrdoSpacing.lg,
                ),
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

/// Крупный заголовок, справа оформление и новый чат.
class _TitleBar extends StatelessWidget {
  const new({required this.backLabel});

  /// `null` — открыт вкладкой, возвращаться некуда.
  final String? backLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = OrdoTabTitle(
      l10n.navChats,
      actions: [
        OrdoRoundButton(
          icon: OrdoIcons.paletteOutlined,
          label: l10n.lookTitle,
          onPressed: () => unawaited(ChatLookScreen.open(context)),
        ),
        OrdoRoundButton(
          icon: OrdoIcons.editSquare,
          label: l10n.chatNew,
          onPressed: () => unawaited(NewChatScreen.open(context)),
        ),
      ],
    );
    final back = backLabel;
    return back == null
        ? title
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChatBackButton(label: back),
              title,
            ],
          );
  }
}

/// Сколько чатов отмечено; «Готово» — обычный список.
class _PickedBar extends StatelessWidget {
  const new({required this.count, required this.onDone});

  final int count;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.screen,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(l10n.chatPicked(count), style: OrdoTypography.title1),
          ),
          TextButton(onPressed: onDone, child: Text(l10n.chatEditDone)),
        ],
      ),
    );
  }
}

/// Что сделать с отмеченными чатами.
class _EditBar extends StatelessWidget {
  const new({
    required this.enabled,
    required this.onRead,
    required this.onHide,
  });

  final bool enabled;
  final VoidCallback onRead;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: enabled ? onRead : null,
                  child: Text(l10n.chatEditRead),
                ),
                TextButton(
                  onPressed: enabled ? onHide : null,
                  child: Text(l10n.chatEditHide),
                ),
              ],
            ),
            Text(
              l10n.chatEditHint,
              style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
