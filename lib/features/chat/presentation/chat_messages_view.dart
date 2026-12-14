import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_feed_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_list_parts.dart';
import 'package:ordo/features/chat/presentation/chat_meta.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/floor_sheets.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/features/chat/presentation/swipe_actions.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Сообщения одного человека подряд срастаются, если между ними меньше
/// пяти минут.
bool sameRun(ChatMessage? a, ChatMessage? b) =>
    a != null &&
    b != null &&
    a.senderId == b.senderId &&
    _plain(a) &&
    _plain(b) &&
    DateUtils.isSameDay(a.createdAt, b.createdAt) &&
    b.createdAt.difference(a.createdAt).abs() < const Duration(minutes: 5);

bool _plain(ChatMessage m) =>
    m.kind != MessageKind.offer && m.kind != MessageKind.deal;

/// Первое непрочитанное: [unread] последних чужих сообщений.
String? firstUnread(List<ChatMessage> messages, int unread) {
  var left = unread;
  String? first;
  for (final m in messages.reversed) {
    if (left == 0) break;
    if (m.mine || m.deleted) continue;
    first = m.id;
    left--;
  }
  return first;
}

/// Лента переписки.
///
/// Открывается на первом непрочитанном. Пока человек читает старое, новые
/// сообщения копятся у кнопки «вниз» и не сдвигают текст под глазами.
class ChatMessagesView extends ConsumerStatefulWidget {
  const new({
    required this.chatId,
    required this.chat,
    required this.skin,
    required this.empty,
    required this.onReply,
    required this.onMenu,
    super.key,
  });

  final String chatId;

  /// `null` — чат ещё не пришёл синхронизацией.
  final ChatSummary? chat;
  final ChatSkin skin;
  final Widget empty;
  final ValueChanged<ChatMessage> onReply;
  final ValueChanged<ChatMessage> onMenu;

  @override
  ConsumerState<ChatMessagesView> createState() => ChatMessagesViewState();
}

class ChatMessagesViewState extends ConsumerState<ChatMessagesView> {
  final _scroll = ScrollController();
  final GlobalKey _targetKey = GlobalKey();
  final DateTime _opened = DateTime.now();

  /// Уже показанные новые сообщения: второй раз не всплывают.
  final _shown = <String>{};

  /// Ушли вверх по переписке: показать «вниз».
  bool _away = false;

  /// Последнее сообщение, которое видно, пока читают старое.
  String? _heldAfter;
  String? _unreadFrom;

  /// Сообщение, к которому перешли: оно ненадолго подсвечено.
  String? _target;
  bool _lit = false;

  Timer? _reading;
  Timer? _expiry;
  Timer? _light;

  ChatFeedProvider get _feed => chatFeedProvider(widget.chatId);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_scrolled);
    unawaited(_open());
    // Истёкшие сообщения инкогнито уходят с экрана сами.
    _expiry = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && (widget.chat?.isIncognito ?? false)) setState(() {});
    });
  }

  @override
  void dispose() {
    _reading?.cancel();
    _expiry?.cancel();
    _light?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final chat = await ref
        .read(chatRepositoryProvider)
        .watchChat(widget.chatId)
        .first;
    if (!mounted) return;
    final unread = chat?.unread ?? 0;
    if (unread > 0) {
      await ref.read(_feed.notifier).ensure(unread);
      if (!mounted) return;
    }
    // Прочитанным отмечаем только после того, как узнали, где остановились.
    // Не на каждое сообщение: в большой группе их несколько в секунду.
    ref.listenManual(_feed, (_, feed) {
      if (!feed.loaded) return;
      if (_unreadFrom == null && unread > 0 && !_shown.contains('')) {
        // Пустая строка — отметка, что место уже искали.
        _shown.add('');
        final from = firstUnread(feed.messages, unread);
        setState(() => _unreadFrom = from);
        if (from != null && unread > 5) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => unawaited(show(from, light: false)),
          );
        }
      }
      _reading ??= Timer(const Duration(milliseconds: 400), () {
        _reading = null;
        unawaited(ref.read(chatRepositoryProvider).markRead(widget.chatId));
      });
    }, fireImmediately: true);
  }

  void _scrolled() {
    final position = _scroll.position;
    if (position.extentAfter < 900) ref.read(_feed.notifier).more();
    final away = position.pixels > 240;
    if (away == _away) return;
    if (away) {
      setState(() {
        _away = true;
        _heldAfter = ref.read(_feed).messages.lastOrNull?.id;
      });
    } else {
      _release();
    }
  }

  /// Вернулись вниз: показываем то, что накопилось.
  void _release() {
    final messages = ref.read(_feed).messages;
    final at = messages.indexWhere((m) => m.id == _heldAfter);
    final held = [
      if (at >= 0)
        for (final m in messages.skip(at + 1))
          if (!m.mine) m,
    ];
    setState(() {
      _away = false;
      _heldAfter = null;
      if (held.isNotEmpty) _unreadFrom = held.first.id;
    });
    if (held.length > 5) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(show(held.first.id, light: false)),
      );
    }
  }

  void toBottom() {
    if (!_scroll.hasClients) return;
    setState(() {
      _away = false;
      _heldAfter = null;
    });
    // Из глубины тысяч сообщений не едем, а перескакиваем.
    if (_scroll.offset > 3000) _scroll.jumpTo(600);
    _scroll.animateTo(
      0,
      duration: OrdoMotion.of(context, OrdoMotion.base),
      curve: OrdoMotion.curve,
    );
  }

  /// Показывает сообщение [id], где бы в переписке оно ни было. `false` —
  /// его уже нет.
  Future<bool> show(String id, {bool light = true}) async {
    if (!await ref.read(_feed.notifier).reach(id) || !mounted) return false;
    setState(() {
      _target = id;
      _lit = light;
      _heldAfter = null;
    });
    await WidgetsBinding.instance.endOfFrame;
    // Высоты сообщений разные и заранее неизвестны, поэтому идём к цели
    // шагами чуть меньше того, что лента держит построенным.
    if (_targetKey.currentContext == null && _scroll.hasClients) {
      _scroll.jumpTo(0);
      await WidgetsBinding.instance.endOfFrame;
      while (mounted &&
          _targetKey.currentContext == null &&
          _scroll.position.extentAfter > 0) {
        final position = _scroll.position;
        _scroll.jumpTo(
          (position.pixels + position.viewportDimension + 200).clamp(
            0,
            position.maxScrollExtent,
          ),
        );
        await WidgetsBinding.instance.endOfFrame;
      }
    }
    final target = _targetKey.currentContext;
    if (!mounted || target == null || !target.mounted) return false;
    await Scrollable.ensureVisible(
      target,
      alignment: light ? 0.5 : 0.75,
      duration: light ? OrdoMotion.of(context, OrdoMotion.base) : Duration.zero,
      curve: OrdoMotion.curve,
    );
    _light?.cancel();
    _light = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _lit = false);
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final feed = ref.watch(_feed);
    final now = DateTime.now();
    var messages = [
      for (final m in feed.messages)
        if (!m.expired(now)) m,
    ];
    if (messages.isEmpty) {
      return feed.loaded ? widget.empty : const SizedBox.shrink();
    }
    var held = 0;
    if (_heldAfter case final id?) {
      final at = messages.indexWhere((m) => m.id == id);
      if (at >= 0) {
        held = messages.length - at - 1;
        messages = messages.sublist(0, at + 1);
      }
    }
    final floor = widget.chat?.kind == ChatKind.floor;
    final offers = floor
        ? ref.watch(chatOffersProvider(widget.chatId)).value ?? const {}
        : const <String, ChatOffer>{};
    final deals = floor
        ? ref.watch(chatDealsProvider(widget.chatId)).value ?? const {}
        : const <String, InterstoreDeal>{};
    final places = {
      for (final (i, m) in messages.indexed) m.id: messages.length - 1 - i,
    };
    return Stack(
      children: [
        ListView.builder(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          findChildIndexCallback: (key) =>
              places[(key as ValueKey<String>).value],
          // Снизу вверх: новое сообщение у поля ввода, список не прыгает
          // при открытии.
          reverse: true,
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.sm + 2,
            OrdoSpacing.sm,
            OrdoSpacing.sm + 2,
            OrdoSpacing.md,
          ),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final at = messages.length - 1 - index;
            return _row(
              l10n,
              messages[at],
              at > 0 ? messages[at - 1] : null,
              at + 1 < messages.length ? messages[at + 1] : null,
              offers,
              deals,
              now,
            );
          },
        ),
        Positioned(
          right: OrdoSpacing.md,
          bottom: OrdoSpacing.md,
          child: DownButton(
            shown: _away,
            held: held,
            palette: widget.skin.palette,
            onTap: toBottom,
          ),
        ),
      ],
    );
  }

  Widget _row(
    AppLocalizations l10n,
    ChatMessage message,
    ChatMessage? previous,
    ChatMessage? next,
    Map<String, ChatOffer> offers,
    Map<String, InterstoreDeal> deals,
    DateTime now,
  ) {
    final chat = widget.chat;
    final palette = widget.skin.palette;
    final unreadHere = message.id == _unreadFrom;
    final first = unreadHere || !sameRun(previous, message);
    final last = next?.id == _unreadFrom || !sameRun(message, next);
    // Имена и фото нужны там, где пишут больше двух людей. Покупатель в
    // чате один, его видно по шапке.
    final named =
        chat != null &&
        chat.kind != ChatKind.direct &&
        !message.mine &&
        !message.fromBuyer;
    final body = switch (message.kind) {
      MessageKind.offer => switch (offers[message.refId]) {
        final offer? => OfferCard(
          offer: offer,
          palette: palette,
          message: message,
          onTake: () => unawaited(showTakeSheet(context, offer)),
        ),
        null => const SizedBox.shrink(),
      },
      MessageKind.deal => switch (deals[message.refId]) {
        final deal? => DealNote(deal: deal, palette: palette),
        null => const SizedBox.shrink(),
      },
      _ => SwipeToReply(
        onReply: chat == null || !chat.canWrite || message.deleted
            ? null
            : () => widget.onReply(message),
        child: WithAvatar(
          message: named ? message : null,
          // Фото — у последнего сообщения подряд.
          show: last,
          child: ChatBubble(
            message: message,
            skin: widget.skin,
            first: first,
            last: last,
            read: chat?.readAt(message.createdAt) ?? false,
            onMenu: chat == null || message.deleted
                ? null
                : () => widget.onMenu(message),
            onReact: chat == null || message.deleted
                ? null
                : (reaction) => unawaited(
                    ref.read(chatRepositoryProvider).react(message, reaction),
                  ),
            onQuote: (id) => unawaited(show(id)),
            showName: named && first,
          ),
        ),
      ),
    };
    final newDay =
        previous == null ||
        !DateUtils.isSameDay(previous.createdAt, message.createdAt);
    final target = message.id == _target;
    return MessageAppear(
      key: ValueKey(message.id),
      animate: message.createdAt.isAfter(_opened) && _shown.add(message.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (newDay)
            ChatPill(
              chatDayText(l10n, message.createdAt, now),
              palette: palette,
            ),
          if (unreadHere) UnreadLine(palette: palette),
          AnimatedContainer(
            key: target ? _targetKey : null,
            duration: OrdoMotion.of(context, OrdoMotion.base),
            decoration: BoxDecoration(
              color: palette.action.withValues(
                alpha: target && _lit ? 0.14 : 0,
              ),
              borderRadius: OrdoRadii.mdAll,
            ),
            child: body,
          ),
        ],
      ),
    );
  }
}
