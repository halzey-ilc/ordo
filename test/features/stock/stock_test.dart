import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/data/powersync_stock_repository.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/unit_story.dart';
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

    test('история телефона: приход, перемещение, продажа, возврат', () async {
      await db.writeTransaction((tx) async {
        await tx.execute(
          'INSERT INTO locations (id, org_id, name, is_active) '
          "VALUES ('l2', ?, 'Дордой', 1)",
          [_org],
        );
        await tx.execute(
          'INSERT INTO serial_units (id, org_id, variant_id, location_id, '
          "condition, status, received_at) VALUES ('u1', ?, 'v1', 'l1', "
          "'new', 'in_stock', '2026-11-01T09:00:00Z')",
          [_org],
        );
        await tx.execute(
          'INSERT INTO transfers (id, org_id, from_location_id, '
          'to_location_id, status, sent_at, received_at) VALUES '
          "('t1', ?, 'l2', 'l1', 'received', '2026-11-02T09:00:00Z', "
          "'2026-11-02T15:00:00Z')",
          [_org],
        );
        await tx.execute(
          'INSERT INTO transfer_lines (id, org_id, transfer_id, variant_id, '
          "serial_unit_id, qty) VALUES ('tl1', ?, 't1', 'v1', 'u1', 1)",
          [_org],
        );
        await tx.execute(
          'INSERT INTO contacts (id, org_id, kind, name) '
          "VALUES ('c1', ?, 'customer', 'Азамат')",
          [_org],
        );
        await tx.execute(
          'INSERT INTO sales (id, org_id, location_id, customer_id, status, '
          "currency, total_minor, completed_at) VALUES ('s1', ?, 'l1', 'c1', "
          "'completed', 'KGS', 6799000, '2026-11-10T12:00:00Z')",
          [_org],
        );
        await tx.execute(
          'INSERT INTO sale_lines (id, org_id, sale_id, variant_id, '
          'serial_unit_id, qty, currency, total_minor) VALUES '
          "('sl1', ?, 's1', 'v1', 'u1', 1, 'KGS', 6799000)",
          [_org],
        );
        await tx.execute(
          'INSERT INTO refunds (id, org_id, sale_id, location_id, currency, '
          "amount_minor, created_at) VALUES ('r1', ?, 's1', 'l1', 'KGS', "
          "6799000, '2026-11-11T10:00:00Z')",
          [_org],
        );
        await tx.execute(
          'INSERT INTO refund_lines (id, org_id, refund_id, sale_line_id, '
          "qty, amount_minor) VALUES ('rl1', ?, 'r1', 'sl1', 1, 6799000)",
          [_org],
        );
      });

      final history = await repository.watchUnitHistory('u1').first;

      expect(history.map((e) => e.kind), [
        UnitEventKind.received,
        UnitEventKind.transferSent,
        UnitEventKind.transferReceived,
        UnitEventKind.sold,
        UnitEventKind.returned,
      ]);
      expect(history.first.place, 'Дордой');
      expect(history[1].place, 'Дордой → ЦУМ');
      expect(history[3].person, 'Азамат');
      expect(history[3].amount, Money.major(67990, Currency.kgs));

      final story = UnitStory.fromJson(const {
        'received': {'supplier': 'Мобайл Опт', 'person': 'Айбек', 'note': '1'},
        'transfers': ['Нурлан'],
        'booking': {
          'code': '0427',
          'at': '2026-12-01T10:00:00Z',
          'buyer': 'Жанара',
          'exact': true,
        },
      });
      final full = story.enrich(history);
      expect(full.first.supplier, 'Мобайл Опт');
      expect(full[1].person, 'Нурлан');
      expect(full[3].person, 'Азамат', reason: 'продажа не меняется');
      expect(full.last.kind, UnitEventKind.booked);
      expect(const UnitStory().enrich(history), history);
    });

    test('фото телефона: строка сразу, документ в очереди', () async {
      await repository.addUnitPhoto(
        _org,
        'u1',
        const UnitPhoto(path: '$_org/u1/a.jpg', isBox: true),
      );
      final photos = await repository.watchUnitPhotos('u1').first;
      expect(photos.single.isBox, isTrue);
      final docs = await db.getAll(
        "SELECT data FROM ps_crud WHERE data LIKE '%unit_photo%'",
      );
      expect(docs.map((d) => d['data']), contains(contains('u1/a.jpg')));
    });
  });
}
