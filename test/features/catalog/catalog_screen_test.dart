import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/features/catalog/data/catalog_providers.dart';
import 'package:ordo/features/catalog/domain/catalog_repository.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';
import 'package:ordo/features/catalog/presentation/catalog_screen.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:ordo/features/sync/presentation/sync_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

class _MockCatalog extends Mock implements CatalogRepository;

CatalogProduct _product(String name, {int onHand = 5}) => CatalogProduct(
  id: name,
  name: name,
  tracking: ProductTracking.quantity,
  variantCount: 1,
  onHand: onHand,
  searchText: name.toLowerCase(),
);

const _pace = StockPace(
  sold: {'iPhone 15': 60},
  places: {
    'iPhone 15': [(locationId: 'a', name: 'ЦУМ', qty: 5)],
  },
);

void main() {
  testWidgets('склад: список, поиск и фильтр без нового чтения базы', (
    tester,
  ) async {
    final catalog = _MockCatalog();
    when(catalog.watchProducts).thenAnswer(
      (_) => Stream.value([
        _product('iPhone 15'),
        _product('Чехол силиконовый'),
        _product('Galaxy S24', onHand: 0),
      ]),
    );
    when(catalog.watchCategories).thenAnswer((_) => Stream.value(const []));
    when(catalog.watchStockPace).thenAnswer((_) => Stream.value(_pace));
    when(catalog.watchCanEdit).thenAnswer((_) => Stream.value(true));
    // Высокий экран: список под подсказками виден целиком.
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var received = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(catalog),
          isManagerProvider.overrideWith((ref) => Stream.value(true)),
          incomingTransfersProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
          syncStateProvider.overrideWith(
            (ref) => Stream.value(
              const SyncState(
                isOnline: false,
                hasSynced: true,
                pendingUploads: 2,
              ),
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: CatalogScreen(
            onOpenProduct: (_) {},
            onIncoming: () {},
            onAction: (action) {
              if (action == StockMenuAction.receive) received++;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('iPhone 15'), findsWidgets);
    expect(find.text('Galaxy S24'), findsOneWidget);
    // 60 продаж за месяц, осталось 5: кончится через два дня.
    expect(find.text('ЗАКОНЧИТСЯ ЧЕРЕЗ 2 ДНЯ'), findsOneWidget);
    expect(find.text('Заказать 23'), findsOneWidget);

    // Приход — в меню «+»: до него не нужно листать каталог.
    await tester.tap(find.bySemanticsLabel('Действия на складе'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Приход'));
    await tester.pumpAndSettle();
    expect(received, 1);

    await tester.enterText(find.byType(TextField), 'ЧЕХОЛ');
    await tester.pumpAndSettle();
    expect(find.text('Чехол силиконовый'), findsOneWidget);
    expect(find.text('iPhone 15'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мало'));
    await tester.pumpAndSettle();
    expect(find.text('Galaxy S24'), findsOneWidget);
    expect(find.text('iPhone 15'), findsNothing);

    verify(catalog.watchProducts).called(1);
  });
}
