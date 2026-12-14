// Подменяем провайдеры в корне дерева теста, вложенных областей нет.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/new_chat_screen.dart';
import 'package:ordo/features/chat/presentation/swipe_actions.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Запоминает, какой чат просили создать.
class _Chats implements ChatRepository {
  final List<({List<String> members, String? title, Duration? ttl})> created =
      [];

  @override
  Future<Result<List<ChatContact>, ChatFailure>> contacts() async => const Ok([
    ChatContact(
      userId: 'u1',
      name: 'Айбек Токтогулов',
      role: 'seller',
      orgName: 'Точка',
    ),
    ChatContact(
      userId: 'u2',
      name: 'Нурлан Бакиев',
      role: 'admin',
      orgName: 'Точка',
    ),
  ]);

  final List<String> looked = [];

  @override
  Future<Result<ChatContact?, ChatFailure>> findByPhone(String phone) async {
    looked.add(phone);
    return Ok(
      phone == '+996700900003'
          ? const ChatContact(
              userId: 'u9',
              name: 'Жанара',
              role: 'person',
              orgName: '',
            )
          : null,
    );
  }

  final List<String> nicknames = [];

  @override
  Future<Result<List<ChatContact>, ChatFailure>> findByNickname(
    String nickname,
  ) async {
    nicknames.add(nickname);
    return const Ok([
      ChatContact(
        userId: 'u7',
        name: 'Бермет',
        role: 'person',
        orgName: '',
        nickname: 'bermet_mobi',
      ),
    ]);
  }

  @override
  Future<Map<String, DateTime>> presence(List<String> ids) async => const {};

  @override
  Future<Result<String, ChatFailure>> create({
    required List<String> memberIds,
    String? title,
    Duration? ttl,
  }) async {
    created.add((members: memberIds, title: title, ttl: ttl));
    // Отказ оставляет на месте: сама переписка этому тесту не нужна.
    return const Err(ChatOffline());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Widget _app(Widget home, _Chats chats) => ProviderScope(
  overrides: [
    chatRepositoryProvider.overrideWithValue(chats),
    myMembershipProvider.overrideWith((_) => Stream.value(null)),
  ],
  child: MaterialApp(
    theme: buildOrdoTheme(),
    locale: const Locale('ru'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  testWidgets('полный номер находит человека, недобранный не ищем', (
    tester,
  ) async {
    final chats = _Chats();
    await tester.pumpWidget(_app(const NewChatScreen(), chats));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    // Поле и поиск ждут, пока человек допечатает: две паузы подряд.
    Future<void> type(String text) async {
      await tester.enterText(field, text);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pumpAndSettle();
    }

    await type('070090000');
    expect(chats.looked, isEmpty);

    await type('0700 900 003');
    expect(chats.looked, ['+996700900003']);
    await tester.tap(find.text('Жанара'));
    await tester.pumpAndSettle();
    expect(chats.created.single.members, ['u9']);

    await type('0700 900 004');
    expect(find.textContaining('не нашли'), findsOneWidget);
  });

  testWidgets('человек находится по нику', (tester) async {
    final chats = _Chats();
    await tester.pumpWidget(_app(const NewChatScreen(), chats));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '@Berm');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pumpAndSettle();
    expect(chats.nicknames, ['berm']);
    expect(find.textContaining('@bermet_mobi'), findsOneWidget);
    await tester.tap(find.text('Бермет'));
    await tester.pumpAndSettle();
    expect(chats.created.single.members, ['u7']);
  });

  testWidgets('группа: люди, затем название, затем создание', (tester) async {
    final chats = _Chats();
    await tester.pumpWidget(_app(const NewChatScreen(), chats));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Новая группа'));
    await tester.pumpAndSettle();
    // Никого не выбрали — дальше нельзя.
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Кого добавить'), findsOneWidget);

    await tester.tap(find.text('Айбек Токтогулов'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Нурлан Бакиев'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Далее · 2'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), ' Смена ЦУМ ');
    await tester.pump();
    await tester.tap(find.text('Создать группу'));
    await tester.pumpAndSettle();

    expect(chats.created.single.members, ['u1', 'u2']);
    expect(chats.created.single.title, 'Смена ЦУМ');
  });

  testWidgets('инкогнито: один человек и срок сутки', (tester) async {
    final chats = _Chats();
    await tester.pumpWidget(_app(const NewChatScreen(), chats));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Инкогнито-чат'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Нурлан Бакиев'));
    await tester.pumpAndSettle();

    expect(chats.created.single.members, ['u2']);
    expect(chats.created.single.ttl, const Duration(hours: 24));
  });

  testWidgets('смахивание влево отвечает, короткое — нет', (tester) async {
    var replies = 0;
    await tester.pumpWidget(
      _app(
        Center(
          child: SwipeToReply(
            onReply: () => replies++,
            child: const SizedBox(width: 300, height: 60, child: Text('Да')),
          ),
        ),
        _Chats(),
      ),
    );
    await tester.drag(find.text('Да'), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(replies, 0);
    await tester.drag(find.byType(SwipeToReply), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(replies, 1);
  });
}
