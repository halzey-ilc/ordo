import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/home/alerts_screen.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/l10n/generated/app_localizations_ru.dart';
import 'package:powersync/powersync.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncSaleRepository repository;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_alerts_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    repository = PowerSyncSaleRepository(
      db: db,
      currentUserId: () => 'u1',
      seesCosts: () => Stream.value(true),
      clock: () => DateTime.utc(2026, 12, 7, 10),
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test(
    'тревога с подробностями, «решено» убирает её и уходит на сервер',
    () async {
      // Строки тревог приходят только с сервера: кладём их мимо очереди.
      await db.execute(
        "INSERT INTO ps_data__alerts (id, data) VALUES ('a1', json_object( "
        "'org_id', 'o1', 'kind', 'cash_mismatch', 'severity', 'critical', "
        "'payload', '{\"expected\": 570000, \"counted\": 560000}', "
        "'created_at', '2026-12-07T09:00:00Z'))",
      );
      final alerts = await repository.watchAlerts().first;
      expect(alerts.single.isCritical, isTrue);
      expect(
        alertDetails(AppLocalizationsRu(), alerts.single),
        matches(RegExp(r'Ожидалось 5\s700.*5\s600')),
      );

      await repository.resolveAlert('a1');
      expect(await repository.watchAlerts().first, isEmpty);
      final tx = (await db.getNextCrudTransaction())!;
      final patch = tx.crud.single;
      expect(patch.table, 'alerts');
      expect(patch.opData, containsPair('resolved_by', 'u1'));
    },
  );
}
