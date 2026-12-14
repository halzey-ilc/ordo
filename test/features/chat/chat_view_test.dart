import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_messages_view.dart';
import 'package:ordo/features/chat/presentation/chat_text.dart';
import 'package:ordo/features/chat/presentation/mention_suggestions.dart';
import 'package:ordo/features/chat/presentation/message_menu.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

final _at = DateTime(2026, 12, 11, 10);

ChatMessage _m(
  String id, {
  String who = 'a',
  String body = 'Привет',
  int minute = 0,
  ChatReaction? my,
  bool deleted = false,
  DateTime? at,
}) => ChatMessage(
  id: id,
  chatId: 'c',
  senderId: who,
  senderName: who,
  mine: who == 'me',
  body: body,
  createdAt: at ?? _at.add(Duration(minutes: minute)),
  myReaction: my,
  reactions: {?my: 1},
  deleted: deleted,
);

Widget _app(Widget child) => MaterialApp(
  theme: buildOrdoTheme(),
  locale: const Locale('ru'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);

void main() {
  test('подряд идущие сообщения срастаются до пяти минут', () {
    expect(sameRun(_m('1'), _m('2', minute: 4)), isTrue);
    expect(sameRun(_m('1'), _m('2', minute: 6)), isFalse);
    expect(sameRun(_m('1'), _m('2', who: 'b')), isFalse);
    expect(sameRun(null, _m('2')), isFalse);
  });

  test('первое непрочитанное считаем по чужим сообщениям', () {
    final list = [_m('1'), _m('2'), _m('3', who: 'me'), _m('4')];
    expect(firstUnread(list, 2), '2');
    expect(firstUnread(list, 0), isNull);
    expect(firstUnread(list, 9), '1');
  });

  test('крупно — только короткие эмодзи', () {
    expect(isJumboText('\u{1F44D}'), isTrue);
    expect(isJumboText('\u{1F44D}\u{1F3FD} \u{2764}\u{FE0F}'), isTrue);
    expect(isJumboText('\u{1F44D} да'), isFalse);
    expect(isJumboText('97 500'), isFalse);
    expect(isJumboText('...'), isFalse);
    expect(isJumboText(' '), isFalse);
    expect(isJumboText('\u{1F44D}' * 4), isFalse);
  });

  test('«@» предлагает людей по имени и нику', () {
    TextEditingValue typed(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    expect(mentionQuery(typed('Привет @Нур'))?.query, 'нур');
    expect(mentionQuery(typed('Привет @'))?.query, '');
    expect(mentionQuery(typed('a@mail')), isNull, reason: 'это почта');
    expect(mentionQuery(typed('@Нурлан, глянь')), isNull);
    ChatPerson person(
      String id,
      String name, {
      String? nick,
      bool me = false,
    }) => ChatPerson(
      userId: id,
      me: me,
      isBuyer: false,
      creator: false,
      name: name,
      nickname: nick,
    );
    final people = [
      person('1', 'Нурлан Бакиев'),
      person('2', 'Айбек', nick: 'nurik'),
      person('3', 'Нур', me: true),
    ];
    expect(mentionMatches(people, 'нур').map((p) => p.userId), ['1']);
    expect(mentionMatches(people, 'nur').map((p) => p.userId), ['2']);
    expect(mentionMatches(people, 'бак').map((p) => p.userId), ['1']);
  });

  testWidgets('двойное касание ставит и снимает сердце', (tester) async {
    final set = <ChatReaction?>[];
    Future<void> doubleTap(ChatMessage message) async {
      await tester.pumpWidget(
        _app(ChatBubble(message: message, showName: false, onReact: set.add)),
      );
      final at = tester.getCenter(find.byType(ChatText));
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tapAt(at);
      await tester.pumpAndSettle();
    }

    await doubleTap(_m('1'));
    await doubleTap(_m('1', my: ChatReaction.heart));
    await doubleTap(_m('1', deleted: true));
    expect(set, [ChatReaction.heart, null]);
  });

  testWidgets('длинное слово и крупный текст не ломают пузырь', (tester) async {
    await tester.pumpWidget(
      _app(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 600),
            textScaler: TextScaler.linear(2),
          ),
          child: SingleChildScrollView(
            child: ChatBubble(
              message: _m('1', body: 'https://ordo.kg/${'a' * 120}'),
              showName: true,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> open(
    WidgetTester tester,
    ChatMessage m,
    ChatSummary chat,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showMessageMenu(
              context,
              message: m,
              chat: chat,
              onReact: (_) {},
            ),
            child: const Text('меню'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('меню'));
    await tester.pumpAndSettle();
  }

  testWidgets('меню: чужое в группе убирает только администратор', (
    tester,
  ) async {
    final theirs = _m('1', at: DateTime.now());
    ChatSummary group({required bool admin}) => ChatSummary(
      id: 'c',
      kind: ChatKind.group,
      unread: 0,
      iAmBuyer: false,
      iAmAdmin: admin,
    );
    await open(tester, theirs, group(admin: false));
    expect(find.text('Ответить'), findsOneWidget);
    expect(find.text('Удалить у всех'), findsNothing);
    expect(find.text('Закрепить'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await open(tester, theirs, group(admin: true));
    expect(find.text('Удалить у всех'), findsOneWidget);
    expect(find.text('Закрепить'), findsOneWidget);
    expect(find.text('Исправить'), findsNothing, reason: 'чужой текст');
  });

  testWidgets('инкогнито не копируется и не закрепляется', (tester) async {
    await open(
      tester,
      _m('1', who: 'me', at: DateTime.now()),
      const ChatSummary(
        id: 'c',
        kind: ChatKind.direct,
        unread: 0,
        iAmBuyer: false,
        ttl: Duration(hours: 1),
      ),
    );
    expect(find.text('Исправить'), findsOneWidget);
    expect(find.text('Скопировать'), findsNothing);
    expect(find.text('Закрепить'), findsNothing);
  });
}
