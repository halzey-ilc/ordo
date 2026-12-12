import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_row.dart';
import 'package:ordo/features/chat/presentation/chat_search_field.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/new_chat_screen.dart';
import 'package:ordo/features/chat/presentation/swipe_actions.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Сообщения» (F-20): клиенты из Market и коллеги в одном списке.
class ChatsScreen extends ConsumerStatefulWidget {
  const new({
    this.backLabel,
    this.canCreate = true,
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

  /// Покупатель без магазина не создаёт чаты: он пишет магазину с витрины.
  final bool canCreate;

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  ChatFilter _filter = ChatFilter.all;
  final _search = TextEditingController();

  /// Отмеченные в режиме «Изм.»; `null` — обычный список.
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

  Widget _row(ChatSummary chat, DateTime now) {
    final picked = _picked;
    final chats = ref.read(chatRepositoryProvider);
    void pick() => setState(() {
      final ids = _picked ??= {};
      if (!ids.remove(chat.id)) ids.add(chat.id);
    });
    final row = ChatRow(
      chat: chat,
      now: now,
      selected: picked?.contains(chat.id),
      onSelect: pick,
      // Долгое нажатие сразу отмечает чат.
      onLongPress: picked == null && widget.canCreate ? pick : null,
    );
    if (picked != null) return KeyedSubtree(key: ValueKey(chat.id), child: row);
    return SwipeChat(
      key: ValueKey(chat.id),
      onRead: chat.unread > 0 ? () => chats.markRead(chat.id) : null,
      onHide: () async {
        await chats.markRead(chat.id);
        await chats.hide(chat.id);
      },
      child: row,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chats = ref.watch(chatsProvider);
    final all = chats.value ?? const <ChatSummary>[];
    final query = _search.text.trim();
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
    return Scaffold(
      backgroundColor: OrdoColors.surface,
      bottomNavigationBar: picked == null
          ? null
          : _EditBar(
              enabled: picked.isNotEmpty,
              onRead: () => _apply((chats, id) => chats.markRead(id)),
              onHide: () => _apply((chats, id) async {
                await chats.markRead(id);
                await chats.hide(id);
              }),
            ),
      body: SafeArea(
        bottom: !widget.isTab,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.screen,
              ),
              sliver: SliverList.list(
                children: [
                  _TitleBar(
                    editing: picked != null,
                    onEdit: visible.isEmpty && picked == null
                        ? null
                        : () => setState(
                            () => _picked = picked == null ? {} : null,
                          ),
                    backLabel: widget.isTab
                        ? null
                        : widget.backLabel ?? l10n.chatBack,
                    onNew: widget.canCreate
                        ? () => NewChatScreen.open(context)
                        : null,
                  ),
                  ChatSearchField(
                    controller: _search,
                    hint: l10n.chatSearch,
                    onChanged: (_) => setState(() {}),
                  ),
                  if (widget.canCreate)
                    ChatTabs(
                      selected: _filter,
                      unread: {
                        for (final filter in ChatFilter.values)
                          filter: totalUnread(all.where(filter.accepts)),
                      },
                      onSelected: (f) => setState(() => _filter = f),
                    ),
                ],
              ),
            ),
            const SliverToBoxAdapter(
              child: Divider(height: 1, color: OrdoColors.border),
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
                      : widget.canCreate
                      ? l10n.chatEmptyHint
                      : l10n.chatEmptyBuyerHint,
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
                  itemBuilder: (context, i) => _row(visible[i], now),
                ),
              ),
            if (widget.canCreate)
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

/// Заголовок по центру: слева «назад», справа «новый чат».
class _TitleBar extends StatelessWidget {
  const new({
    required this.backLabel,
    required this.onNew,
    required this.onEdit,
    required this.editing,
  });

  final String? backLabel;
  final VoidCallback? onNew;
  final VoidCallback? onEdit;
  final bool editing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: OrdoSizes.control,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.navChats, style: OrdoTypography.head),
          ),
          if (backLabel case final label?)
            Align(
              alignment: Alignment.centerLeft,
              child: ChatBackButton(label: label),
            )
          else if (onEdit != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onEdit,
                child: Text(editing ? l10n.chatEditDone : l10n.chatEdit),
              ),
            ),
          if (onNew != null)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: l10n.chatNew,
                onPressed: onNew,
                icon: const Icon(
                  OrdoIcons.editSquare,
                  color: OrdoColors.primary,
                ),
              ),
            ),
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
