import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/powersync_sale_repository.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_draft.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/sync/data/supabase_remote_writer.dart';
import 'package:powersync/powersync.dart';

/// Сервер с плохой связью: каждый третий вызов обрывается, причём через
/// раз — уже после записи, когда ответ до телефона не дошёл.
class _FlakyServer implements RemoteWriter {
  final documents = <String, Map<String, Object?>>{};
  int calls = 0;
  int repeats = 0;

  @override
  Future<void> call(String function, Map<String, Object?> payload) async {
    calls++;
    final lost = calls % 3 == 0;
    const error = RemoteWriteException(message: 'нет связи');
    if (lost && calls.isOdd) throw error;
    final id = payload['id']! as String;
    if (documents.containsKey(id)) repeats++;
    documents[id] = payload;
    if (lost) throw error;
  }

  @override
  Future<void> upsert(String table, Map<String, Object?> row) async {}

  @override
  Future<void> update(String table, String id, Map<String, Object?> c) async {}

  @override
  Future<void> delete(String table, String id) async {}
}

void main() {
  const sales = 120;
  const location = WorkLocation(id: 'l1', orgId: 'o1', name: 'ЦУМ');
  final variant = StockVariant(
    variantId: 'v1',
    productId: 'p1',
    productName: 'Чехол',
    variantName: '',
    isSerial: false,
    salePrice: Money.major(900, Currency.kgs),
    minPrice: Money.major(500, Currency.kgs),
  );

  test('час без интернета: 120 продаж, приложение закрыли посередине, '
      'связь рвётся — ни потерь, ни дублей', () async {
    final dir = await Directory.systemTemp.createTemp('ordo_offline_');
    var now = DateTime.utc(2026, 12, 11, 8);

    Future<PowerSyncDatabase> open() async {
      final db = PowerSyncDatabase(
        schema: ordoSchema,
        path: '${dir.path}/shop.db',
      );
      await db.initialize();
      return db;
    }

    Future<void> sell(PowerSyncDatabase db, int count) async {
      final repository = PowerSyncSaleRepository(
        db: db,
        currentUserId: () => 'u1',
        seesCosts: () => Stream.value(false),
        clock: () => now,
      );
      for (var i = 0; i < count; i++) {
        final draft = SaleDraft.create(
          lines: [CartLine(variant: variant, unitPrice: variant.salePrice)],
          payments: {PaymentMethod.cash: variant.salePrice},
          allowBelowMin: false,
        ).valueOrNull!;
        final sold = await repository.completeSale(location, draft);
        expect(sold.isOk, isTrue);
        now = now.add(const Duration(seconds: 30));
      }
    }

    var db = await open();
    await sell(db, sales ~/ 2);
    // Телефон выключился: всё, что продано, уже на диске.
    await db.close();
    db = await open();
    await sell(db, sales ~/ 2);

    Future<int> count(String sql) async =>
        (await db.get('SELECT count(*) AS n FROM $sql'))['n'] as int;
    expect(await count('sales'), sales);

    // Интернет вернулся, но плохой. PowerSync повторяет ту же транзакцию.
    final server = _FlakyServer();
    final uploader = CrudUploader(server, LocalRejectionStore(db));
    for (var attempt = 0; attempt < sales * 3; attempt++) {
      final transaction = await db.getNextCrudTransaction();
      if (transaction == null) break;
      try {
        await uploader.upload(transaction);
      } on RemoteWriteException {
        continue;
      }
    }

    expect(server.documents, hasLength(sales));
    expect(server.repeats, greaterThan(0), reason: 'повторы были');
    expect(await count('ps_crud'), 0);
    expect(await count(uploadRejectionsTable), 0);
    final stock = await db.get(
      "SELECT sum(qty) AS n FROM stock_balances WHERE variant_id = 'v1'",
    );
    expect(stock['n'], -sales, reason: 'остаток сошёлся с продажами');

    await db.close();
    await dir.delete(recursive: true);
  });
}
