import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

Money _som(int v) => Money.major(v, Currency.kgs);

final _case = StockVariant(
  variantId: 'v2',
  productId: 'p2',
  productName: 'Чехол',
  variantName: '',
  isSerial: false,
  salePrice: _som(900),
  minPrice: _som(500),
);

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late ProviderContainer container;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_undo_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    var ids = 0;
    String newId() => 'id-${++ids}';
    DateTime clock() => DateTime.utc(2026, 12, 8, 10);
    await db.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p2', 'org-1', 'Чехол', 'quantity')",
    );
    await db.execute(
      'INSERT INTO product_variants (id, org_id, product_id, name) '
      "VALUES ('v2', 'org-1', 'p2', '')",
    );
    container = ProviderContainer(
      overrides: [
        saleRepositoryProvider.overrideWithValue(
          PowerSyncSaleRepository(
            db: db,
            currentUserId: () => 'u1',
            seesCosts: () => Stream.value(false),
            newId: newId,
            clock: clock,
          ),
        ),
        shiftRepositoryProvider.overrideWithValue(
          PowerSyncShiftRepository(
            db: db,
            currentUserId: () => 'u1',
            newId: newId,
            clock: clock,
          ),
        ),
        workLocationsProvider.overrideWith(
          (ref) => Stream.value(const [
            WorkLocation(id: 'l1', orgId: 'org-1', name: 'ЦУМ'),
          ]),
        ),
      ],
    );
    container.listen(currentLocationProvider, (_, _) {});
    await container.read(workLocationsProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    await dir.delete(recursive: true);
  });

  test('«Вернуть» оформляет возврат и кладёт чек обратно в кассу', () async {
    final vm = container.read(cashierViewModelProvider.notifier)
      ..addVariant(_case)
      ..addVariant(_case);
    final sale = (await vm.complete()).valueOrNull!;
    expect(container.read(cashierViewModelProvider).lines, isEmpty);
    expect(CashierViewModel.canUndo(sale), isTrue);

    final result = await vm.undo(sale);
    expect(result.valueOrNull, _som(1800));

    final state = container.read(cashierViewModelProvider);
    expect(state.lines.single.qty, 2);
    final refunded = await db.get(
      'SELECT SUM(amount_minor) AS s FROM refunds',
    );
    expect(refunded['s'], 180000);
  });
}
