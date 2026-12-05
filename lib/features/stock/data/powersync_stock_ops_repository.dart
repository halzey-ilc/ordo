import 'dart:convert';

import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/data/powersync_stock_repository.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';
import 'package:sqlite_async/sqlite_async.dart';

/// Перемещение, списание и ревизия в локальной базе PowerSync. Каждое
/// действие меняет остатки на устройстве сразу и уходит на сервер одним
/// документом.
final class PowerSyncStockOpsRepository implements StockOpsRepository {
  new({
    required this._db,
    required this._currentUserId,
    String Function()? newId,
    DateTime Function()? clock,
  }) : _newId = newId ?? uuid.v4,
       _clock = clock ?? DateTime.now;

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;
  final String Function() _newId;
  final DateTime Function() _clock;

  static const _unitColumns =
      'u.id AS unit_id, u.imei1, u.serial_number, $variantColumns';

  @override
  Stream<bool> watchIsManager() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(false);
    return _db
        .watch(
          'SELECT 1 FROM memberships WHERE user_id = ? AND is_active = 1 '
          "AND role IN ('owner', 'admin') LIMIT 1",
          parameters: [userId],
        )
        .map((rows) => rows.isNotEmpty)
        .distinct();
  }

  @override
  Stream<List<WorkLocation>> watchOrgLocations() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(const []);
    return _db
        .watch(
          '''
          SELECT l.id, l.org_id, l.name FROM locations l
          JOIN memberships m ON m.org_id = l.org_id
          WHERE m.user_id = ? AND m.is_active = 1 AND l.is_active = 1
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
  Stream<List<IncomingTransfer>> watchIncoming() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(const []);
    return _db
        .watch(
          '''
          SELECT t.id, t.to_location_id, t.sent_at, t.created_at,
                 f.name AS from_name, d.name AS to_name,
                 (SELECT coalesce(sum(qty), 0) FROM transfer_lines
                  WHERE transfer_id = t.id) AS n
          FROM transfers t
          JOIN locations f ON f.id = t.from_location_id
          JOIN locations d ON d.id = t.to_location_id
          JOIN memberships m ON m.org_id = t.org_id
          WHERE t.status = 'in_transit' AND m.user_id = ? AND m.is_active = 1
            AND (m.role IN ('owner', 'admin') OR t.to_location_id IN (
              SELECT location_id FROM membership_locations
              WHERE membership_id = m.id))
          ORDER BY t.sent_at DESC
          ''',
          parameters: [userId],
        )
        .map(
          (rows) => [
            for (final row in rows)
              IncomingTransfer(
                id: row['id']! as String,
                fromName: row['from_name'] as String? ?? '',
                toLocationId: row['to_location_id']! as String,
                toName: row['to_name'] as String? ?? '',
                count: row['n'] as int? ?? 0,
                sentAt: DateTime.parse(
                  row['sent_at'] as String? ??
                      row['created_at'] as String? ??
                      _clock().toUtc().toIso8601String(),
                ),
              ),
          ],
        );
  }

  @override
  Future<List<MoveItem>> unitsAt(
    String locationId,
    StockVariant variant,
  ) async {
    final rows = await _db.getAll(
      'SELECT u.id AS unit_id, u.imei1, u.serial_number FROM serial_units u '
      "WHERE u.location_id = ? AND u.variant_id = ? AND u.status = 'in_stock' "
      'ORDER BY u.received_at',
      [locationId, variant.variantId],
    );
    return [
      for (final row in rows)
        MoveItem(
          variant: variant,
          unitId: row['unit_id']! as String,
          imei: row['imei1'] as String? ?? row['serial_number'] as String?,
        ),
    ];
  }

  @override
  Future<Result<MoveItem, StockOpsFailure>?> itemByCode(
    String locationId,
    String code,
  ) async {
    final trimmed = code.trim();
    final digits = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
    if (digits.length == 15 && Imei.parse(digits).isOk) {
      final row = await _db.getOptional(
        '''
        SELECT $_unitColumns, u.location_id, u.status
        FROM serial_units u
        JOIN product_variants v ON v.id = u.variant_id
        JOIN products p ON p.id = v.product_id
        WHERE u.imei1 = ? OR u.imei2 = ?
        ORDER BY CASE u.status WHEN 'in_stock' THEN 0 ELSE 1 END
        LIMIT 1
        ''',
        [digits, digits],
      );
      if (row == null) return null;
      if (row['location_id'] != locationId || row['status'] != 'in_stock') {
        return const Err(OpsUnitNotHere());
      }
      return Ok(_unitFromRow(row));
    }
    final variant = await _db.getOptional(
      'SELECT $variantColumns $variantFrom AND (v.barcode = ? OR v.sku = ?) '
      'LIMIT 1',
      [trimmed, trimmed],
    );
    if (variant == null) return null;
    return Ok(MoveItem(variant: variantFromRow(variant)));
  }

  MoveItem _unitFromRow(Map<String, Object?> row) => MoveItem(
    variant: variantFromRow(row),
    unitId: row['unit_id']! as String,
    imei: row['imei1'] as String? ?? row['serial_number'] as String?,
  );

  String _now() => _clock().toUtc().toIso8601String();

  Future<void> _stock(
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

  /// Телефоны должны лежать в точке: иначе сервер отверг бы документ уже
  /// после того, как продавец ушёл с экрана.
  Future<bool> _unitsHere(String locationId, List<MoveItem> items) async {
    for (final item in items) {
      final unitId = item.unitId;
      if (unitId == null) continue;
      final row = await _db.getOptional(
        'SELECT 1 FROM serial_units WHERE id = ? AND location_id = ? '
        "AND status = 'in_stock'",
        [unitId, locationId],
      );
      if (row == null) return false;
    }
    return true;
  }

  List<Map<String, Object?>> _lines(List<MoveItem> items) => [
    for (final item in items)
      {
        'id': _newId(),
        'variant_id': item.variant.variantId,
        'serial_unit_id': ?item.unitId,
        'qty': item.isUnit ? 1 : item.qty,
      },
  ];

  @override
  Future<Result<String, StockOpsFailure>> sendTransfer(
    WorkLocation from,
    WorkLocation to,
    List<MoveItem> items,
  ) async {
    if (items.isEmpty) return const Err(OpsEmpty());
    if (from.id == to.id) return const Err(OpsSameLocation());
    if (!await _unitsHere(from.id, items)) return const Err(OpsUnitNotHere());
    final id = _newId();
    final now = _now();
    final lines = _lines(items);
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO transfers (id, org_id, from_location_id, to_location_id, '
        'status, sent_at, created_at, updated_at) '
        "VALUES (?, ?, ?, ?, 'in_transit', ?, ?, ?)",
        [id, from.orgId, from.id, to.id, now, now, now],
      );
      for (final line in lines) {
        await tx.execute(
          'INSERT INTO transfer_lines (id, org_id, transfer_id, variant_id, '
          'serial_unit_id, qty, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [
            line['id'],
            from.orgId,
            id,
            line['variant_id'],
            line['serial_unit_id'],
            line['qty'],
            now,
          ],
        );
        if (line['serial_unit_id'] case final String unitId) {
          await tx.execute(
            "UPDATE serial_units SET status = 'in_transfer', updated_at = ? "
            'WHERE id = ?',
            [now, unitId],
          );
        }
        await _stock(
          tx,
          from,
          line['variant_id']! as String,
          -(line['qty']! as int),
          now,
        );
      }
      await _outbox(tx, id, 'transfer', {
        'id': id,
        'from_location_id': from.id,
        'to_location_id': to.id,
        'lines': lines,
      });
    });
    return Ok(id);
  }

  @override
  Future<Result<String, StockOpsFailure>> receiveTransfer(
    IncomingTransfer transfer,
  ) async {
    final now = _now();
    await _db.writeTransaction((tx) async {
      final header = await tx.getOptional(
        'SELECT org_id FROM transfers WHERE id = ?',
        [transfer.id],
      );
      final orgId = header?['org_id'] as String? ?? '';
      final to = WorkLocation(
        id: transfer.toLocationId,
        orgId: orgId,
        name: transfer.toName,
      );
      final lines = await tx.getAll(
        'SELECT variant_id, serial_unit_id, qty FROM transfer_lines '
        'WHERE transfer_id = ?',
        [transfer.id],
      );
      for (final line in lines) {
        if (line['serial_unit_id'] case final String unitId) {
          await tx.execute(
            "UPDATE serial_units SET status = 'in_stock', location_id = ?, "
            'updated_at = ? WHERE id = ?',
            [to.id, now, unitId],
          );
        }
        await _stock(
          tx,
          to,
          line['variant_id']! as String,
          line['qty'] as int? ?? 1,
          now,
        );
      }
      await tx.execute(
        "UPDATE transfers SET status = 'received', received_at = ?, "
        'updated_at = ? WHERE id = ?',
        [now, now, transfer.id],
      );
      await _outbox(tx, _newId(), 'transfer_receive', {'id': transfer.id});
    });
    return Ok(transfer.id);
  }

  @override
  Future<Result<String, StockOpsFailure>> writeOff(
    WorkLocation location,
    WriteOffReason reason,
    List<MoveItem> items, {
    String? note,
  }) async {
    if (items.isEmpty) return const Err(OpsEmpty());
    if (!await watchIsManager().first) return const Err(OpsNotAllowed());
    if (!await _unitsHere(location.id, items)) {
      return const Err(OpsUnitNotHere());
    }
    final id = _newId();
    final now = _now();
    final lines = _lines(items);
    await _db.writeTransaction((tx) async {
      for (final line in lines) {
        if (line['serial_unit_id'] case final String unitId) {
          await tx.execute(
            "UPDATE serial_units SET status = 'written_off', updated_at = ? "
            'WHERE id = ?',
            [now, unitId],
          );
        }
        await _stock(
          tx,
          location,
          line['variant_id']! as String,
          -(line['qty']! as int),
          now,
        );
      }
      await _outbox(tx, id, 'write_off', {
        'id': id,
        'location_id': location.id,
        'reason': reason.code,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'lines': lines,
      });
    });
    return Ok(id);
  }

  @override
  Future<List<CountItem>> countSheet(String locationId) async {
    final units = await _db.getAll(
      '''
      SELECT $_unitColumns FROM serial_units u
      JOIN product_variants v ON v.id = u.variant_id
      JOIN products p ON p.id = v.product_id
      WHERE u.location_id = ? AND u.status = 'in_stock'
      ORDER BY p.name, v.name, u.received_at
      ''',
      [locationId],
    );
    final goods = await _db.getAll(
      '''
      SELECT b.qty AS expected, $variantColumns FROM stock_balances b
      JOIN product_variants v ON v.id = b.variant_id
      JOIN products p ON p.id = v.product_id
      WHERE b.location_id = ? AND b.qty <> 0 AND p.tracking <> 'serial'
      ORDER BY p.name, v.name
      ''',
      [locationId],
    );
    return [
      for (final row in units)
        CountItem(
          variant: variantFromRow(row),
          expected: 1,
          unitId: row['unit_id']! as String,
          imei: row['imei1'] as String? ?? row['serial_number'] as String?,
        ),
      for (final row in goods)
        CountItem(
          variant: variantFromRow(row),
          expected: row['expected']! as int,
        ),
    ];
  }

  @override
  Future<Result<String, StockOpsFailure>> postCount(
    WorkLocation location,
    List<CountItem> items,
  ) async {
    if (!await watchIsManager().first) return const Err(OpsNotAllowed());
    final id = _newId();
    final now = _now();
    await _db.writeTransaction((tx) async {
      for (final item in items) {
        final delta = item.delta;
        if (delta == 0) continue;
        if (item.unitId case final unitId?) {
          await tx.execute(
            'UPDATE serial_units SET status = ?, updated_at = ? WHERE id = ?',
            [if (delta < 0) 'written_off' else 'in_stock', now, unitId],
          );
        }
        await _stock(tx, location, item.variant.variantId, delta, now);
      }
      await _outbox(tx, id, 'inventory', {
        'id': id,
        'location_id': location.id,
        'lines': [
          for (final item in items)
            {
              'id': _newId(),
              'variant_id': item.variant.variantId,
              'serial_unit_id': ?item.unitId,
              'expected_qty': item.expected,
              'counted_qty': item.counted,
            },
        ],
      });
    });
    return Ok(id);
  }

  Future<void> _outbox(
    SqliteWriteContext tx,
    String id,
    String kind,
    Map<String, Object?> payload,
  ) => tx.execute(
    'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
    [id, kind, jsonEncode(payload)],
  );
}
