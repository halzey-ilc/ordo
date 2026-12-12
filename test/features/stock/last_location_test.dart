import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/stock/data/powersync_stock_repository.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_location_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    await db.execute(
      'INSERT INTO memberships (id, org_id, user_id, role, is_active) '
      "VALUES ('m1', 'o1', 'u1', 'owner', 1)",
    );
    await db.execute(
      'INSERT INTO locations (id, org_id, name, is_active) VALUES '
      "('l1', 'o1', 'Old Bishkek', 1), ('l2', 'o1', 'ЦУМ', 1)",
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  /// Новый контейнер на той же базе — как перезапуск приложения.
  Future<ProviderContainer> launch() async {
    final container = ProviderContainer(
      overrides: [
        stockRepositoryProvider.overrideWithValue(
          PowerSyncStockRepository(db: db, currentUserId: () => 'u1'),
        ),
      ],
    )..listen(currentLocationProvider, (_, _) {});
    await container.read(workLocationsProvider.future);
    await container.read(lastLocationIdProvider.future);
    return container;
  }

  Future<void> saved(String? id) async {
    for (var i = 0; i < 50; i++) {
      final row = await db.getOptional('SELECT location_id FROM last_location');
      if (row?['location_id'] == id) return;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('Точка $id не сохранилась');
  }

  test('после перезапуска касса остаётся в выбранной точке', () async {
    final first = await launch();
    expect(first.read(currentLocationProvider)?.id, 'l1');
    final target = first
        .read(workLocationsProvider)
        .value!
        .firstWhere((l) => l.id == 'l2');
    first.read(currentLocationProvider.notifier).select(target);
    await saved('l2');
    first.dispose();

    final second = await launch();
    expect(second.read(currentLocationProvider)?.id, 'l2');
    second.dispose();
  });

  test('закрытая точка не подставляется', () async {
    await db.execute(
      "INSERT INTO last_location (id, location_id) VALUES ('u1', 'l2')",
    );
    await db.execute("UPDATE locations SET is_active = 0 WHERE id = 'l2'");
    final container = await launch();
    expect(container.read(currentLocationProvider)?.id, 'l1');
    container.dispose();
  });
}
