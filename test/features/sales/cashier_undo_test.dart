import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/powersync_cart_store.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/data/powersync_shift_repository.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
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
        cartStoreProvider.overrideWithValue(
          PowerSyncCartStore(db: db, currentUserId: () => 'u1'),
        ),
        workLocationsProvider.overrideWith(
          (ref) => Stream.value(const [
            WorkLocation(id: 'l1', orgId: 'org-1', name: 'ЦУМ'),
          ]),
        ),
      ],
    )..listen(currentLocationProvider, (_, _) {});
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
    final refunded = await db.get('SELECT SUM(amount_minor) AS s FROM refunds');
    expect(refunded['s'], 180000);
  });

  test('отложенный до срока чек убирается сам, бессрочный остаётся', () async {
    final vm = container.read(cashierViewModelProvider.notifier)
      ..addVariant(_case)
      ..hold()
      ..holdItem(
        _case,
        until: DateTime.now().add(const Duration(milliseconds: 50)),
      );
    final cancelled = vm.holdItem(
      _case,
      until: DateTime.now().add(const Duration(days: 1)),
    );
    expect(container.read(cashierViewModelProvider).held, hasLength(3));
    vm.releaseHeld(cancelled);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(container.read(cashierViewModelProvider).held.single.until, isNull);
    expect(container.read(expiredHoldsProvider), hasLength(1));
  });

  test('чеки кассы переживают закрытие приложения', () async {
    ProviderContainer open() => ProviderContainer(
      overrides: [
        cartStoreProvider.overrideWithValue(
          PowerSyncCartStore(db: db, currentUserId: () => 'u1'),
        ),
      ],
    );
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 100));

    final first = open()..read(cashierViewModelProvider);
    await settle();
    first.read(cashierViewModelProvider.notifier)
      ..addVariant(_case)
      ..setCustomer(const Customer(name: 'Жанара', phone: '+996555000003'))
      ..hold()
      ..addVariant(_case)
      ..setQty(0, 3)
      ..setLineTotal(0, _som(2500));
    await settle();
    first.dispose();

    final second = open()..read(cashierViewModelProvider);
    await settle();
    final state = second.read(cashierViewModelProvider);
    expect(state.held.single.customer?.name, 'Жанара');
    expect(state.held.single.total, _som(900));
    expect(state.lines.single.qty, 3);
    expect(state.toPay, _som(2500));
    second.dispose();

    // Начали новый чек раньше, чем прочитался старый: целы оба.
    final third = open();
    third.read(cashierViewModelProvider.notifier).addVariant(_case);
    await settle();
    final merged = third.read(cashierViewModelProvider);
    expect(merged.lines.single.qty, 1);
    expect(merged.held, hasLength(2));
    third.dispose();

    // Чужой черновик на том же телефоне не виден.
    final other = PowerSyncCartStore(db: db, currentUserId: () => 'u9');
    expect((await other.load()).held, isEmpty);
  });
}
