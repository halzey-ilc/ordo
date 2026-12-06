import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/data/powersync_stock_repository.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

const _org = 'org-1';
const _user = 'user-1';
const _imei = '490154203237518';
const _imei2 = '356938035643809';

void main() {
  group('Imei', () {
    test('15 цифр с контрольной цифрой, пробелы и дефисы допустимы', () {
      final imei = Imei.parse('49-015420-323751-8').valueOrNull;
      expect(imei?.value, _imei);
      expect(imei?.display, '49 015420 323751 8');
    });

    test('неверная контрольная цифра и длина', () {
      expect(
        Imei.parse('490154203237519').failureOrNull,
        isA<ImeiBadChecksum>(),
      );
      expect(
        Imei.parse('49015420323751').failureOrNull,
        isA<ImeiWrongLength>(),
      );
      expect(Imei.parse(' ').failureOrNull, isA<ImeiEmpty>());
    });

    test('IMEI находится в тексте наклейки', () {
      expect(Imei.find('IMEI1: $_imei S/N F2LX')?.value, _imei);
      expect(Imei.find('EAN 4600000000017'), isNull);
    });
  });

  group('PowerSyncStockRepository', () {
    late Directory dir;
    late PowerSyncDatabase db;
    late PowerSyncStockRepository repository;
    var ids = 0;
    const location = WorkLocation(id: 'l1', orgId: _org, name: 'ЦУМ');

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('ordo_stock_');
      db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
      await db.initialize();
      ids = 0;
      repository = PowerSyncStockRepository(
        db: db,
        currentUserId: () => _user,
        newId: () => 'id-${++ids}',
        clock: () => DateTime.utc(2026, 12, 5, 10),
      );
      // Данные с сервера: магазин, точка, каталог.
      await db.writeTransaction((tx) async {
        await tx.execute(
          'INSERT INTO memberships (id, org_id, user_id, role, is_active) '
          "VALUES ('m1', ?, ?, 'owner', 1)",
          [_org, _user],
        );
        await tx.execute(
          'INSERT INTO locations (id, org_id, name, is_active) '
          "VALUES ('l1', ?, 'ЦУМ', 1)",
          [_org],
        );
        await tx.execute(
          'INSERT INTO products (id, org_id, name, tracking) VALUES '
          "('p1', ?, 'iPhone 15', 'serial'), ('p2', ?, 'Чехол', 'quantity')",
          [_org, _org],
        );
        await tx.execute(
          'INSERT INTO product_variants (id, org_id, product_id, name, '
          'barcode, price_currency, sale_price_minor, min_price_minor) VALUES '
          "('v1', ?, 'p1', '128 ГБ', '0194253', 'KGS', 6799000, 6500000), "
          "('v2', ?, 'p2', '', '4600000000017', 'KGS', 90000, 50000)",
          [_org, _org],
        );
      });
      for (
        var tx = await db.getNextCrudTransaction();
        tx != null;
        tx = await db.getNextCrudTransaction()
      ) {
        await tx.complete();
      }
    });

    tearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });

    Future<StockVariant> variant(String barcode) async =>
        ((await repository.lookup(barcode)) as VariantMatch).variant;

    test('точки владельца', () async {
      expect(await repository.watchWorkLocations().first, [location]);
    });

    test('поиск по коду: штрихкод, новый IMEI, неизвестный код', () async {
      expect((await variant('4600000000017')).productName, 'Чехол');
      expect(await repository.lookup(_imei), isA<NewImei>());
      expect(await repository.lookup('123'), isA<UnknownCode>());
    });

    test(
      'приход: остатки и телефоны сразу, на сервер — один документ',
      () async {
        final phone = await variant('0194253');
        final cases = await variant('4600000000017');

        final result = await repository.postReceipt(location, [
          ReceiptLine(
            variant: phone,
            imei1: Imei.parse(_imei).valueOrNull,
            unitCost: Money.major(62640, Currency.kgs),
          ),
          ReceiptLine(variant: cases, qty: 5),
        ]);

        expect(result.isOk, isTrue);
        expect(await repository.watchQty('l1', 'v2').first, 5);
        expect(await repository.lookup(_imei), isA<UnitMatch>());

        final tx = (await db.getNextCrudTransaction())!;
        final doc = tx.crud.singleWhere((e) => e.table == documentOutboxTable);
        expect(doc.opData!['kind'], 'receipt');
        final payload = jsonDecode(
          doc.opData!['payload']! as String,
        ) as Map<String, Object?>;
        final lines = payload['lines']! as List<Object?>;
        expect(payload['location_id'], 'l1');
        expect(lines, hasLength(2));
        expect((lines.first! as Map)['unit_cost_minor'], 6264000);
        expect(((lines.first! as Map)['serial'] as Map)['imei1'], _imei);
        expect((lines.last! as Map)['qty'], 5);
      },
    );

    test('приход в долларах: валюта, курс, подсказка курса', () async {
      final phone = await variant('0194253');
      final rate = FxRate(
        from: Currency.usd,
        to: Currency.kgs,
        micros: 89500000,
      );
      expect(await repository.watchRate(Currency.usd).first, isNull);

      await repository.postReceipt(location, [
        ReceiptLine(
          variant: phone,
          imei1: Imei.parse(_imei).valueOrNull,
          unitCost: const Money(72050, Currency.usd),
        ),
      ], rate: rate);

      expect(await repository.watchRate(Currency.usd).first, rate);
      final tx = (await db.getNextCrudTransaction())!;
      final doc = tx.crud.singleWhere((e) => e.table == documentOutboxTable);
      final payload =
          jsonDecode(doc.opData!['payload']! as String) as Map<String, Object?>;
      expect(payload['currency'], 'USD');
      expect(payload['fx_rate_micros'], 89500000);
      final line = (payload['lines']! as List<Object?>).single! as Map;
      expect(line['unit_cost_minor'], 72050);
    });

    test('дубль IMEI со складом и внутри прихода', () async {
      final phone = await variant('0194253');
      final imei = Imei.parse(_imei).valueOrNull;
      await repository.postReceipt(location, [
        ReceiptLine(variant: phone, imei1: imei),
      ]);

      final again = await repository.postReceipt(location, [
        ReceiptLine(variant: phone, imei1: imei),
      ]);
      expect(again.failureOrNull, isA<ImeiInStock>());

      final twice = await repository.postReceipt(location, [
        ReceiptLine(variant: phone, imei1: Imei.parse(_imei2).valueOrNull),
        ReceiptLine(variant: phone, imei1: Imei.parse(_imei2).valueOrNull),
      ]);
      expect(twice.failureOrNull, isA<ImeiInStock>());
    });

    test('телефон без IMEI не принимается', () async {
      final phone = await variant('0194253');
      final result = await repository.postReceipt(location, [
        ReceiptLine(variant: phone),
      ]);
      expect(result.failureOrNull, isA<SerialNeedsImei>());
    });
  });
}
