// Подменяем провайдеры в корне дерева теста, вложенных областей нет.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_messages_view.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Группа с тысячей сообщений: отдаёт только запрошенный конец.
class _Big implements ChatRepository {
  new({this.unread = 0});

  final int unread;
  final List<ChatMessage> all = [for (var i = 0; i < 1000; i++) message(i)];
  final _changes = StreamController<void>.broadcast();
  int biggest = 0;
  int reads = 0;

  static ChatMessage message(int i, {String who = ''}) => ChatMessage(
    id: 'm$i',
    chatId: 'c',
    senderId: who.isEmpty ? 'u${i ~/ 3 % 150}' : who,
    senderName: 'Продавец',
    mine: who == 'me',
    // Высоты разные: место сообщения заранее не посчитать.
    body: 'Сообщение $i ${'слово ' * (i % 17)}',
    createdAt: DateTime(2026, 12, 11).add(Duration(minutes: i)),
  );

  void add(ChatMessage m) {
    all.add(m);
    _changes.add(null);
  }

  @override
  Stream<ChatSummary?> watchChat(String chatId) => Stream.value(
    ChatSummary(
      id: 'c',
      kind: ChatKind.group,
      unread: unread,
      iAmBuyer: false,
      membersCount: 200,
    ),
  );

  @override
  Stream<List<ChatMessage>> watchMessages(
    String chatId, {
    required int limit,
  }) async* {
    biggest = biggest < limit ? limit : biggest;
    List<ChatMessage> last() =>
        all.sublist(all.length > limit ? all.length - limit : 0);
    yield last();
    await for (final _ in _changes.stream) {
      yield last();
    }
  }

  @override
  Future<int> depthOf(String chatId, String messageId) async {
    final at = all.indexWhere((m) => m.id == messageId);
    return at < 0 ? 0 : all.length - at;
  }

  @override
  Future<void> markRead(String chatId) async => reads++;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  final view = GlobalKey<ChatMessagesViewState>();

  Future<void> pump(WidgetTester tester, _Big chats) async {
    await tester.binding.setSurfaceSize(const Size(390, 700));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(chats)],
        child: MaterialApp(
          theme: buildOrdoTheme(),
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: ChatMessagesView(
              key: view,
              chatId: 'c',
              chat: ChatSummary(
                id: 'c',
                kind: ChatKind.group,
                unread: chats.unread,
                iAmBuyer: false,
                membersCount: 200,
              ),
              skin: const ChatSkin(),
              empty: const SizedBox.shrink(),
              onReply: (_) {},
              onMenu: (_) {},
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder message(int i) => find.textContaining('Сообщение $i ');

  testWidgets('строим только видимое, историю подгружаем при прокрутке', (
    tester,
  ) async {
    final chats = _Big();
    await pump(tester, chats);
    expect(message(999), findsOneWidget);
    expect(find.byType(ChatBubble).evaluate().length, lessThan(40));
    expect(chats.biggest, 60);
    for (var i = 0; i < 16; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 600));
    expect(chats.biggest, greaterThan(60));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('переход к далёкому сообщению находит его', (tester) async {
    final chats = _Big();
    await pump(tester, chats);
    unawaited(view.currentState!.show('m640'));
    for (var i = 0; i < 160; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(message(640), findsOneWidget);
    final at = tester.getCenter(message(640)).dy;
    expect(at, inInclusiveRange(100, 600));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('открывается на первом непрочитанном', (tester) async {
    final chats = _Big(unread: 90);
    await pump(tester, chats);
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Новые сообщения'), findsOneWidget);
    expect(message(910), findsOneWidget);
    expect(chats.reads, greaterThan(0));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('читают старое — новые копятся у кнопки «вниз»', (tester) async {
    final chats = _Big();
    await pump(tester, chats);
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pump(const Duration(milliseconds: 600));
    final before = tester.getTopLeft(find.byType(ChatBubble).first);
    for (var i = 1000; i < 1003; i++) {
      chats.add(_Big.message(i));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.getTopLeft(find.byType(ChatBubble).first), before);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byIcon(OrdoIcons.expandMore));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    expect(message(1002), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
