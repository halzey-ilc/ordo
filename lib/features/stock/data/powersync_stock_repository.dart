import 'dart:async';
import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_repository.dart';
import 'package:ordo/features/stock/domain/unit_story.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';
import 'package:sqlite_async/sqlite_async.dart';

/// Выборка варианта с товаром: общая для прихода, кассы и поиска.
const variantColumns = '''
  v.id AS variant_id, p.id AS product_id, p.name AS product_name,
  v.name AS variant_name, p.tracking, v.sale_price_minor, v.min_price_minor,
  v.price_currency, v.barcode, v.warranty_months, p.photo_path
''';

const variantFrom = '''
  FROM product_variants v
  JOIN products p ON p.id = v.product_id
  WHERE v.archived_at IS NULL AND p.archived_at IS NULL
''';

StockVariant variantFromRow(Map<String, Object?> row) {
  final currency =
      Currency.fromCode(row['price_currency'] as String? ?? 'KGS') ??
      Currency.kgs;
  return StockVariant(
    variantId: row['variant_id']! as String,
    productId: row['product_id']! as String,
    productName: row['product_name'] as String? ?? '',
    variantName: row['variant_name'] as String? ?? '',
    isSerial: row['tracking'] == 'serial',
    salePrice: Money(row['sale_price_minor'] as int? ?? 0, currency),
    minPrice: Money(row['min_price_minor'] as int? ?? 0, currency),
    barcode: row['barcode'] as String?,
    warrantyMonths: row['warranty_months'] as int?,
    photoPath: row['photo_path'] as String?,
  );
}

final _log = Logger('stock');

/// Склад в локальной базе PowerSync.
final class PowerSyncStockRepository implements StockRepository {
  new({
    required this._db,
    required this._currentUserId,
    this._rpc,
    String Function()? newId,
    DateTime Function()? clock,
  }) : _newId = newId ?? uuid.v4,
       _clock = clock ?? DateTime.now;

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;

  /// Вызов функции сервера; `null` — только данные телефона.
  final Future<Object?> Function(String function, Map<String, Object?> params)?
  _rpc;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Каталог в памяти для поиска: поиск идёт на каждую букву, а каталог
  /// меняется редко.
  List<Map<String, Object?>>? _catalog;

  /// Тексты для поиска, строка в строку с [_catalog].
  List<String> _searchTexts = const [];
  StreamSubscription<void>? _catalogChanges;
  Future<List<Map<String, Object?>>>? _catalogLoading;

  /// Отписка от изменений каталога: вызывает провайдер при выходе.
  Future<void> dispose() async {
    await _catalogChanges?.cancel();
  }

  /// Читает каталог заранее, в фоне: первая буква поиска в кассе не ждёт
  /// чтения 10 000 товаров (на дешёвом телефоне — около секунды).
  void warmUp() => unawaited(_catalogRows());

  Future<List<Map<String, Object?>>> _catalogRows() {
    // После синхронизации каталог перечитывается сразу, а поиск до конца
    // перечитывания идёт по прежнему: доли секунды старой цены лучше, чем
    // пауза на каждой букве после каждой синхронизации. Продажа берёт цену
    // из строки товара в момент добавления, сервер её проверяет.
    _catalogChanges ??= _db
        .onChange(const ['products', 'product_variants'])
        .listen((_) => unawaited(_reloadCatalog()));
    return switch (_catalog) {
      final cached? => Future.syncValue(cached),
      null => _reloadCatalog(),
    };
  }

  Future<List<Map<String, Object?>>> _reloadCatalog() =>
      _catalogLoading ??= () async {
        try {
          final rows = await _db.getAll(
            'SELECT $variantColumns $variantFrom ORDER BY p.name, v.name',
          );
          final texts = [for (final row in rows) _searchText(row)];
          _searchTexts = texts;
          return _catalog = rows;
        } finally {
          _catalogLoading = null;
        }
      }();

  @override
  Future<String?> lastLocationId() async {
    final userId = _currentUserId();
    if (userId == null) return null;
    final row = await _db.getOptional(
      'SELECT location_id FROM $lastLocationTable WHERE id = ?',
      [userId],
    );
    return row?['location_id'] as String?;
  }

  @override
  Future<void> rememberLocation(String locationId) async {
    final userId = _currentUserId();
    if (userId == null) return;
    await _db.execute(
      'INSERT OR REPLACE INTO $lastLocationTable (id, location_id) '
      'VALUES (?, ?)',
      [userId, locationId],
    );
  }

  @override
  Stream<List<WorkLocation>> watchWorkLocations() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(const []);
    return _db
        .watch(
          '''
          SELECT l.id, l.org_id, l.name
          FROM locations l
          JOIN memberships m ON m.org_id = l.org_id
          WHERE m.user_id = ? AND m.is_active = 1 AND l.is_active = 1
            AND (m.role IN ('owner', 'admin') OR l.id IN (
              SELECT location_id FROM membership_locations
              WHERE membership_id = m.id))
          ORDER BY l.name
          ''',
          parameters: [userId],
        )
        .map(
          (rows) => [
            for (final row in rows)
              WorkLocation(
                id: row['id']! as String,
                orgId: row['org_id']! as String,
                name: row['name'] as String? ?? '',
              ),
          ],
        );
  }

  @override
  Future<ScanMatch> lookup(String code) async {
    final trimmed = code.trim();
    final digits = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
    if (digits.length == 15) {
      if (Imei.parse(digits) case Ok(value: final imei)) {
        final row = await _db.getOptional(
          '''
          SELECT id FROM serial_units WHERE imei1 = ? OR imei2 = ?
          ORDER BY CASE WHEN status IN ('in_stock', 'reserved', 'in_transfer')
                   THEN 0 ELSE 1 END, received_at DESC
          LIMIT 1
          ''',
          [imei.value, imei.value],
        );
        if (row != null) {
          final unit = await _loadUnit(row['id']! as String);
          if (unit != null) return UnitMatch(unit);
        }
        return NewImei(imei);
      }
    }
    final variant = await _db.getOptional(
      'SELECT $variantColumns $variantFrom AND (v.barcode = ? OR v.sku = ?) '
      'LIMIT 1',
      [trimmed, trimmed],
    );
    if (variant != null) return VariantMatch(variantFromRow(variant));
    return UnknownCode(trimmed);
  }

  @override
  Future<List<StockVariant>> searchVariants(
    String query, {
    bool? serial,
  }) async {
    final rows = await _catalogRows();
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final texts = _searchTexts;
    return [
      for (final (i, row) in rows.indexed)
        if (serial == null || (row['tracking'] == 'serial') == serial)
          if (words.every(texts[i].contains)) variantFromRow(row),
    ];
  }

  // SQLite не умеет lower() для кириллицы: приводим в Dart, один раз на
  // загрузку каталога, а не на каждую букву поиска.
  static String _searchText(Map<String, Object?> row) => [
    row['product_name'],
    row['variant_name'],
    row['barcode'],
  ].whereType<String>().join(' ').toLowerCase();

  @override
  Stream<SerialUnit?> watchUnit(String unitId) => _db
      .watch(
        'SELECT 1',
        triggerOnTables: const [
          'serial_units',
          'serial_unit_costs',
          'product_variants',
        ],
      )
      .asyncMap((_) => _loadUnit(unitId));

  @override
  Stream<List<UnitEvent>> watchUnitHistory(String unitId) => _db
      .watch(_unitHistoryQuery, parameters: List.filled(6, unitId))
      .map(
        (rows) => [
          for (final row in rows)
            if (_unitEventKinds[row['kind']] case final kind?)
              UnitEvent(
                kind: kind,
                at: DateTime.parse(row['at'] as String),
                amount: switch ((row['amount'], row['currency'])) {
                  (final int minor, final String code) => Money(
                    minor,
                    Currency.fromCode(code) ?? Currency.kgs,
                  ),
                  _ => null,
                },
                place: row['place'] as String?,
                person: row['person'] as String?,
              ),
        ],
      );

  @override
  Future<UnitStory> unitStory(String unitId) async {
    try {
      final json = await _rpc?.call('unit_story', {'p_unit': unitId});
      if (json is Map<String, Object?>) return UnitStory.fromJson(json);
    } on Object catch (e) {
      // Нет сети или телефон ещё не дошёл до сервера: история с телефона
      // уже на экране, дополнить её можно в следующий раз.
      _log.fine('История телефона без сервера: $unitId', e);
    }
    return const UnitStory();
  }

  @override
  Stream<List<UnitPhoto>> watchUnitPhotos(String unitId) => _db
      .watch(
        'SELECT path, is_box FROM unit_photos WHERE serial_unit_id = ? '
        'ORDER BY created_at, id',
        parameters: [unitId],
      )
      .map(
        (rows) => [
          for (final row in rows)
            UnitPhoto(path: row['path']! as String, isBox: row['is_box'] == 1),
        ],
      );

  @override
  Future<void> addUnitPhoto(
    String orgId,
    String unitId,
    UnitPhoto photo,
  ) async {
    final id = _newId();
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO unit_photos '
        '(id, org_id, serial_unit_id, path, is_box, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [
          id,
          orgId,
          unitId,
          photo.path,
          if (photo.isBox) 1 else 0,
          _clock().toUtc().toIso8601String(),
        ],
      );
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) '
        "VALUES (?, 'unit_photo', ?)",
        [
          _newId(),
          jsonEncode({
            'id': id,
            'serial_unit_id': unitId,
            'path': photo.path,
            'is_box': photo.isBox,
          }),
        ],
      );
    });
  }

  static const Map<String, UnitEventKind> _unitEventKinds = {
    'received': UnitEventKind.received,
    'trade_in': UnitEventKind.tradeIn,
    'transfer_sent': UnitEventKind.transferSent,
    'transfer_received': UnitEventKind.transferReceived,
    'sold': UnitEventKind.sold,
    'returned': UnitEventKind.returned,
  };

  // Приход — только если телефон не пришёл через trade-in: тогда первым
  // событием будет сам trade-in. Точка прихода — откуда его впервые
  // перевезли, иначе та, где он сейчас.
  static const _unitHistoryQuery = '''
    SELECT 'received' AS kind, u.received_at AS at, NULL AS amount,
           NULL AS currency, l.name AS place, NULL AS person
    FROM serial_units u
    LEFT JOIN locations l ON l.id = coalesce((
      SELECT tr.from_location_id FROM transfer_lines tl
      JOIN transfers tr ON tr.id = tl.transfer_id
      WHERE tl.serial_unit_id = u.id ORDER BY tr.sent_at LIMIT 1
    ), u.location_id)
    WHERE u.id = ?1 AND u.received_at IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM trade_ins t WHERE t.serial_unit_id = u.id)
    UNION ALL
    SELECT 'trade_in', t.created_at, t.valuation_minor, t.currency, l.name,
           c.name
    FROM trade_ins t
    LEFT JOIN locations l ON l.id = t.location_id
    LEFT JOIN contacts c ON c.id = t.customer_id
    WHERE t.serial_unit_id = ?2
    UNION ALL
    SELECT 'transfer_sent', tr.sent_at, NULL, NULL,
           coalesce(lf.name, '') || ' → ' || coalesce(lt.name, ''), NULL
    FROM transfer_lines tl
    JOIN transfers tr ON tr.id = tl.transfer_id
    LEFT JOIN locations lf ON lf.id = tr.from_location_id
    LEFT JOIN locations lt ON lt.id = tr.to_location_id
    WHERE tl.serial_unit_id = ?3 AND tr.sent_at IS NOT NULL
    UNION ALL
    SELECT 'transfer_received', tr.received_at, NULL, NULL, lt.name, NULL
    FROM transfer_lines tl
    JOIN transfers tr ON tr.id = tl.transfer_id
    LEFT JOIN locations lt ON lt.id = tr.to_location_id
    WHERE tl.serial_unit_id = ?4 AND tr.received_at IS NOT NULL
    UNION ALL
    SELECT 'sold', coalesce(s.completed_at, s.created_at), sl.total_minor,
           sl.currency, l.name, c.name
    FROM sale_lines sl
    JOIN sales s ON s.id = sl.sale_id
    LEFT JOIN locations l ON l.id = s.location_id
    LEFT JOIN contacts c ON c.id = s.customer_id
    WHERE sl.serial_unit_id = ?5 AND s.cancelled_at IS NULL
    UNION ALL
    SELECT 'returned', r.created_at, rl.amount_minor, r.currency, l.name, NULL
    FROM refund_lines rl
    JOIN refunds r ON r.id = rl.refund_id
    JOIN sale_lines sl ON sl.id = rl.sale_line_id
    LEFT JOIN locations l ON l.id = r.location_id
    WHERE sl.serial_unit_id = ?6
    ORDER BY at
  ''';

  Future<SerialUnit?> _loadUnit(String unitId) async {
    final row = await _db.getOptional(
      '''
      SELECT u.id AS unit_id, u.location_id, u.status, u.condition,
             u.received_at, u.created_at, u.imei1, u.imei2, u.serial_number,
             u.battery_pct, l.name AS location_name,
             c.cost_minor, c.currency AS cost_currency,
             $variantColumns
      FROM serial_units u
      JOIN product_variants v ON v.id = u.variant_id
      JOIN products p ON p.id = v.product_id
      LEFT JOIN locations l ON l.id = u.location_id
      LEFT JOIN serial_unit_costs c ON c.id = u.id
      WHERE u.id = ?
      ''',
      [unitId],
    );
    if (row == null) return null;
    final costCurrency = Currency.fromCode(
      row['cost_currency'] as String? ?? '',
    );
    final received =
        row['received_at'] as String? ?? row['created_at'] as String?;
    return SerialUnit(
      id: row['unit_id']! as String,
      variant: variantFromRow(row),
      locationId: row['location_id']! as String,
      locationName: row['location_name'] as String? ?? '',
      status: UnitStatus.fromCode(row['status'] as String?),
      condition: UnitCondition.fromCode(row['condition'] as String?),
      receivedAt: received == null
          ? _clock().toUtc()
          : DateTime.parse(received),
      imei1: row['imei1'] as String?,
      imei2: row['imei2'] as String?,
      serialNumber: row['serial_number'] as String?,
      batteryPct: row['battery_pct'] as int?,
      cost: switch ((row['cost_minor'], costCurrency)) {
        (final int minor, final Currency currency) => Money(minor, currency),
        _ => null,
      },
    );
  }

  @override
  Stream<int> watchQty(String locationId, String variantId) => _db
      .watch(
        'SELECT coalesce(sum(qty), 0) AS n FROM stock_balances '
        'WHERE location_id = ? AND variant_id = ?',
        parameters: [locationId, variantId],
      )
      .map((rows) => rows.first['n']! as int);

  @override
  Stream<bool> watchSeesCosts() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(false);
    return _db
        .watch(
          'SELECT role, permissions FROM memberships '
          'WHERE user_id = ? AND is_active = 1 LIMIT 1',
          parameters: [userId],
        )
        .map((rows) {
          if (rows.isEmpty) return false;
          final role = rows.first['role'];
          if (role == 'owner') return true;
          if (role != 'admin') return false;
          final permissions = rows.first['permissions'];
          if (permissions is! String || permissions.isEmpty) return false;
          final decoded = jsonDecode(permissions);
          return decoded is Map && decoded['finance'] == true;
        })
        .distinct();
  }

  @override
  Stream<FxRate?> watchRate(Currency from) => _db
      .watch(
        'SELECT rate_micros FROM fx_rates WHERE from_currency = ? '
        "AND to_currency = 'KGS' ORDER BY effective_at DESC LIMIT 1",
        parameters: [from.code],
      )
      .map((rows) {
        final micros = rows.isEmpty ? null : rows.first['rate_micros'];
        if (micros is! int || micros <= 0) return null;
        return FxRate(from: from, to: Currency.kgs, micros: micros);
      })
      .distinct();

  @override
  Future<Result<String, StockFailure>> postReceipt(
    WorkLocation location,
    List<ReceiptLine> lines, {
    FxRate? rate,
    String? supplier,
    String? invoice,
  }) async {
    final currency = rate?.from ?? Currency.kgs;
    if (lines.isEmpty) return const Err(ReceiptEmpty());
    final seen = <String>{};
    for (final line in lines) {
      if (!line.variant.isSerial) continue;
      final imei = line.imei1;
      if (imei == null) return const Err(SerialNeedsImei());
      for (final i in [imei, ?line.imei2]) {
        if (!seen.add(i.value)) return Err(ImeiInStock(i));
      }
    }
    // Дубли со складом проверяем до записи: сервер всё равно отверг бы
    // приход целиком, но продавец узнал бы об этом только после связи.
    for (final imei in seen) {
      final dup = await _db.getOptional(
        'SELECT 1 FROM serial_units WHERE (imei1 = ? OR imei2 = ?) '
        "AND status IN ('in_stock', 'reserved', 'in_transfer')",
        [imei, imei],
      );
      if (dup != null) return Err(ImeiInStock(Imei.parse(imei).valueOrNull!));
    }

    final seesCosts = await watchSeesCosts().first;
    final receiptId = _newId();
    final now = _clock().toUtc().toIso8601String();
    final payloadLines = <Map<String, Object?>>[];

    await _db.writeTransaction((tx) async {
      for (final line in lines) {
        final lineId = _newId();
        // Цена не в валюте прихода — не пишем: сервер принял бы её за
        // доллары или сомы и исказил бы прибыль.
        final cost = seesCosts && line.unitCost?.currency == currency
            ? line.unitCost
            : null;
        final payload = <String, Object?>{
          'id': lineId,
          'variant_id': line.variant.variantId,
          'qty': line.variant.isSerial ? 1 : line.qty,
          'unit_cost_minor': ?cost?.amountMinor,
        };
        if (line.variant.isSerial) {
          final unitId = _newId();
          payload['serial'] = {
            'id': unitId,
            'imei1': line.imei1?.value,
            if (line.imei2 case final imei2?) 'imei2': imei2.value,
            'condition': line.condition.code,
            'battery_pct': ?line.batteryPct,
          };
          await tx.execute(
            'INSERT INTO serial_units (id, org_id, variant_id, location_id, '
            'imei1, imei2, condition, battery_pct, status, received_at, '
            'created_at, updated_at) '
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'in_stock', ?, ?, ?)",
            [
              unitId,
              location.orgId,
              line.variant.variantId,
              location.id,
              line.imei1?.value,
              line.imei2?.value,
              line.condition.code,
              line.batteryPct,
              now,
              now,
              now,
            ],
          );
        }
        payloadLines.add(payload);
        await _addStock(
          tx,
          location,
          line.variant.variantId,
          line.variant.isSerial ? 1 : line.qty,
          now,
        );
      }
      // Курс партии сразу становится подсказкой для следующего прихода;
      // сервер запишет свой такой же из документа.
      if (rate != null) {
        await tx.execute(
          'INSERT INTO fx_rates (id, org_id, from_currency, to_currency, '
          "rate_micros, effective_at, source) VALUES (?, ?, ?, 'KGS', ?, ?, "
          "'manual')",
          [_newId(), location.orgId, rate.from.code, rate.micros, now],
        );
      }
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) '
        "VALUES (?, 'receipt', ?)",
        [
          receiptId,
          jsonEncode({
            'id': receiptId,
            'location_id': location.id,
            'currency': currency.code,
            if (rate != null) 'fx_rate_micros': rate.micros,
            'supplier': ?supplier,
            'note': ?invoice,
            'lines': payloadLines,
          }),
        ],
      );
    });
    return Ok(receiptId);
  }

  /// Локальный остаток меняется сразу, до ответа сервера. Сервер посчитает
  /// свой остаток из движений, и синхронизация заменит это значение.
  Future<void> _addStock(
    SqliteWriteContext tx,
    WorkLocation location,
    String variantId,
    int qty,
    String now,
  ) => addLocalStock(
    tx,
    orgId: location.orgId,
    locationId: location.id,
    variantId: variantId,
    qty: qty,
    now: now,
    newId: _newId,
  );
}

/// Изменение остатка внутри чужой транзакции (касса).
Future<void> addLocalStock(
  SqliteWriteContext tx, {
  required String orgId,
  required String locationId,
  required String variantId,
  required int qty,
  required String now,
  required String Function() newId,
}) async {
  final existing = await tx.getOptional(
    'SELECT id FROM stock_balances WHERE location_id = ? AND variant_id = ?',
    [locationId, variantId],
  );
  if (existing == null) {
    await tx.execute(
      'INSERT INTO stock_balances (id, org_id, location_id, variant_id, '
      'qty, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
      [newId(), orgId, locationId, variantId, qty, now],
    );
  } else {
    await tx.execute(
      'UPDATE stock_balances SET qty = qty + ?, updated_at = ? WHERE id = ?',
      [qty, now, existing['id']],
    );
  }
}
