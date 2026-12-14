// Подменяем провайдеры в корне дерева теста, вложенных областей нет.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/torg_desk.dart';
import 'package:ordo/features/market/presentation/torg_notice.dart';
import 'package:ordo/features/market/presentation/torg_strip.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

import 'torg_haggle_test.dart' show request;

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('ru'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child!,
  ),
  home: Scaffold(
    body: Align(alignment: Alignment.topCenter, child: child),
  ),
);

class _Desk extends TorgDesk {
  @override
  TorgDeskState build() => TorgDeskState(notice: request(ask: 92000));
}

void main() {
  testWidgets('в переписке — полоска, касание разворачивает карточку', (
    tester,
  ) async {
    final inChat = ValueNotifier(false);
    addTearDown(inChat.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          torgDeskProvider.overrideWith(_Desk.new),
          isManagerProvider.overrideWith((_) => Stream.value(false)),
        ],
        child: _app(
          TorgNoticeHost(
            onOpen: (_) {},
            child: ValueListenableBuilder(
              valueListenable: inChat,
              builder: (_, chat, _) =>
                  chat ? const TorgStrip() : const SizedBox(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TorgNoticeCard), findsOneWidget);

    inChat.value = true;
    await tester.pumpAndSettle();
    expect(find.byType(TorgNoticeCard), findsNothing);
    expect(find.text('Покупатель просит'), findsOneWidget);
    expect(tester.getSize(find.byType(TorgStrip)).height, lessThan(60));

    await tester.tap(find.text('Покупатель просит'));
    await tester.pumpAndSettle();
    expect(find.text('Отдать'), findsOneWidget);

    // Вышли из чата — карточка на обычном месте.
    inChat.value = false;
    await tester.pumpAndSettle();
    expect(find.byType(TorgNoticeCard), findsOneWidget);

    inChat.value = true;
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(OrdoIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('Покупатель просит'), findsNothing);
  });

  testWidgets('цена и кнопка прямо в карточке: отдать одним касанием', (
    tester,
  ) async {
    final sent = <Money>[];
    await tester.pumpWidget(
      _app(
        TorgNoticeCard(
          request: request(ask: 92000),
          manager: false,
          onLater: () {},
          onOpen: () {},
          onAnswer: (p) async {
            sent.add(p);
            return const Ok(null);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отдать'));
    await tester.pumpAndSettle();
    expect(sent, [Money.major(92000, Currency.kgs)]);
    // Уведомление не должно закрывать пол-экрана.
    expect(tester.getSize(find.byType(TorgNoticeCard)).height, lessThan(170));
  });

  testWidgets('просьба ниже минимума: продавцу только стол торга', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        TorgNoticeCard(
          request: request(ask: 80000),
          manager: false,
          onLater: () {},
          onOpen: () {},
          onAnswer: (_) async => const Err(MarketBelowMinPrice()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Отдать'), findsNothing);
    expect(find.text('Торговаться'), findsOneWidget);
  });

  testWidgets('поздравление уходит само и только один раз', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      _app(
        OrdoCelebration(
          title: 'Договорились!',
          amount: '92 000 сом',
          action: 'Отлично',
          onDone: () => done++,
        ),
      ),
    );
    await tester.tap(find.text('Отлично'));
    await tester.pump(OrdoMotion.celebrateHold);
    expect(done, 1);
  });
}
