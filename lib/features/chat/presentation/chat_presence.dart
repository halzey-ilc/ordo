import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_presence.g.dart';

/// Чаще не спрашиваем: «в сети» с точностью до минуты хватает, а батарея
/// и трафик у продавца не бесконечные.
const _beat = Duration(minutes: 1);

/// Отмечает меня «в сети», пока приложение на экране.
@Riverpod(keepAlive: true)
void presenceBeat(Ref ref) {
  void touch() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    unawaited(ref.read(chatRepositoryProvider).presence(const []));
  }

  final timer = Timer.periodic(_beat, (_) => touch());
  final listener = AppLifecycleListener(onResume: touch);
  ref
    ..onDispose(timer.cancel)
    ..onDispose(listener.dispose);
  touch();
}

/// Когда были люди. Ключ — id через запятую: список сравнивался бы по
/// ссылке, и каждый кадр начинал бы новый опрос.
@riverpod
Stream<Map<String, DateTime>> chatPresence(Ref ref, String userIds) async* {
  final ids = userIds.split(',').where((id) => id.isNotEmpty).toList();
  if (ids.isEmpty) return;
  final ticks = StreamController<void>();
  final timer = Timer.periodic(_beat, (_) => ticks.add(null));
  ref
    ..onDispose(timer.cancel)
    ..onDispose(ticks.close);
  final chats = ref.watch(chatRepositoryProvider);
  yield await chats.presence(ids);
  await for (final _ in ticks.stream) {
    yield await chats.presence(ids);
  }
}

/// «в сети», «в сети 5 мин назад». Так фраза не зависит от пола человека.
String? presenceText(AppLocalizations l10n, DateTime? seenAt, DateTime now) {
  if (seenAt == null) return null;
  final passed = now.difference(seenAt);
  if (isOnline(seenAt, now)) return l10n.chatOnline;
  if (passed.inMinutes < 60) return l10n.chatSeenMinutes(passed.inMinutes);
  final today = DateTime(now.year, now.month, now.day);
  final local = seenAt.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  if (day == today) return l10n.chatSeenHours(passed.inHours);
  if (today.difference(day).inHours <= 25) return l10n.chatSeenYesterday;
  return l10n.chatSeenDate(DateFormat('d MMM', 'ru').format(local));
}

/// Отметка приходит раз в минуту, ещё минута — запас на медленную сеть.
bool isOnline(DateTime? seenAt, DateTime now) =>
    seenAt != null && now.difference(seenAt) < _beat * 2;
