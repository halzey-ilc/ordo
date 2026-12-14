// Подменяем провайдеры в корне дерева теста, вложенных областей нет.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies
import 'dart:convert';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_attach_sheet.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

class _Gallery implements DeviceGallery {
  new({this.access = true, this.broken});

  final bool access;

  /// Снимок, который удалили, пока шторка открыта.
  final String? broken;

  @override
  Future<bool> open() async => access;

  @override
  Future<void> openSettings() async {}

  @override
  Future<List<GalleryAlbum>> albums() async => const [
    (id: 'all', name: 'Все', count: 12),
  ];

  @override
  Future<List<GalleryPhoto>> photos(String albumId, int from, int to) async => [
    for (var i = from; i < to && i < 12; i++) (id: '$i', width: 1, height: 1),
  ];

  @override
  Future<Uint8List?> thumbnail(GalleryPhoto photo) async => _png;

  @override
  Future<Uint8List?> forSending(GalleryPhoto photo) async =>
      photo.id == broken ? null : Uint8List.fromList([int.parse(photo.id)]);
}

/// Открывает шторку и возвращает то, что она отдала чату.
Future<ChatAttachment? Function()> _open(
  WidgetTester tester,
  DeviceGallery gallery,
) async {
  // Шторка рассчитана на телефон, а не на квадрат по умолчанию.
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  ChatAttachment? result;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deviceGalleryProvider.overrideWithValue(gallery),
        currentLocationProvider.overrideWithValue(null),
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
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await showAttachSheet(
                context,
                chat: const ChatSummary(
                  id: 'c',
                  kind: ChatKind.direct,
                  title: 'Тимур',
                  unread: 0,
                  iAmBuyer: false,
                ),
              ),
              child: const Text('открыть'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('открыть'));
  await tester.pumpAndSettle();
  return () => result;
}

void main() {
  testWidgets('фото уходят в том порядке, в котором их отметили', (
    tester,
  ) async {
    final result = await _open(tester, _Gallery());
    await tester.tap(find.bySemanticsLabel('Фото 3'));
    await tester.tap(find.bySemanticsLabel('Фото 1'));
    await tester.pumpAndSettle();
    expect(find.text('Выбрано 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Коробка и чек');
    await tester.tap(find.bySemanticsLabel('Отправить 2 фото'));
    await tester.pumpAndSettle();

    final sent = result()! as AttachedPhotos;
    expect(sent.photos.map((p) => p.single), [2, 0]);
    expect(sent.caption, 'Коробка и чек');
  });

  testWidgets('без доступа остаются камера и кнопка доступа', (tester) async {
    await _open(tester, _Gallery(access: false));
    expect(find.text('Камера'), findsOneWidget);
    expect(find.text('Открыть доступ'), findsOneWidget);
    expect(find.text('Галерея'), findsOneWidget);
  });

  testWidgets('удалённый снимок не отправляется молча', (tester) async {
    final result = await _open(tester, _Gallery(broken: '0'));
    await tester.tap(find.bySemanticsLabel('Фото 1'));
    await tester.tap(find.bySemanticsLabel('Фото 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Отправить 2 фото'));
    await tester.pump();
    await tester.pump();

    expect(result(), isNull);
    expect(find.text('Выбрано 1'), findsOneWidget);
  });
}
