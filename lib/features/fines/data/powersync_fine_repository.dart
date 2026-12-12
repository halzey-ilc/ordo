import 'dart:convert';

import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/fines/domain/fine.dart';
import 'package:ordo/features/fines/domain/fine_repository.dart';
import 'package:powersync/powersync.dart';

/// Пишет в локальную базу: штраф назначается и без сети, на сервер уходит
/// обычной очередью, права там проверяет RLS.
final class PowerSyncFineRepository implements FineRepository {
  new({
    required this._db,
    required this._currentUserId,
    this._clock = DateTime.now,
  });

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;
  final DateTime Function() _clock;

  String _now() => _clock().toUtc().toIso8601String();

  @override
  Stream<List<Fine>> watchFines(String orgId, {required DateTime from}) => _db
      .watch(
        '''
        SELECT f.id, f.membership_id, f.reason, f.note, f.amount_minor,
               f.status, f.created_at,
               coalesce(nullif(trim(p.full_name), ''), p.phone) AS member_name
        FROM fines f
        LEFT JOIN memberships m ON m.id = f.membership_id
        LEFT JOIN profiles p ON p.id = m.user_id
        WHERE f.org_id = ? AND f.created_at >= ?
        ORDER BY f.created_at DESC
        LIMIT 500
        ''',
        parameters: [orgId, from.toUtc().toIso8601String()],
      )
      .map(
        (rows) => [
          for (final row in rows)
            Fine(
              id: row['id']! as String,
              membershipId: row['membership_id'] as String? ?? '',
              memberName: row['member_name'] as String?,
              reason: FineReason.fromCode(row['reason'] as String?),
              note: row['note'] as String?,
              amount: Money(row['amount_minor'] as int? ?? 0, Currency.kgs),
              isCancelled: row['status'] == 'cancelled',
              createdAt:
                  DateTime.tryParse(row['created_at'] as String? ?? '') ??
                  _clock(),
            ),
        ],
      );

  @override
  Future<String?> suspectOf(String alertId) async {
    final alert = await _db.getOptional(
      'SELECT org_id, payload FROM alerts WHERE id = ?',
      [alertId],
    );
    final raw = alert?['payload'] as String?;
    if (alert == null || raw == null) return null;
    final payload = jsonDecode(raw);
    if (payload is! Map) return null;
    // Сервер пишет, кто закрыл смену или отменил чек; для цены ниже
    // минимума известен только чек — берём его продавца.
    var userId = payload['closed_by'] ?? payload['cancelled_by'];
    if (userId == null && payload['sale_id'] != null) {
      final sale = await _db.getOptional(
        'SELECT seller_id FROM sales WHERE id = ?',
        [payload['sale_id']],
      );
      userId = sale?['seller_id'];
    }
    if (userId == null) return null;
    final member = await _db.getOptional(
      'SELECT id FROM memberships WHERE org_id = ? AND user_id = ? '
      "AND role = 'seller' AND is_active = 1",
      [alert['org_id'], userId],
    );
    return member?['id'] as String?;
  }

  @override
  Future<Result<String, FineFailure>> issue(FineDraft draft) =>
      _db.writeTransaction((tx) async {
        final alertId = draft.alertId;
        if (alertId != null) {
          final twin = await tx.getOptional(
            'SELECT id FROM fines WHERE alert_id = ? AND membership_id = ? '
            "AND status = 'active'",
            [alertId, draft.membershipId],
          );
          if (twin != null) return const Err(FineAlreadyIssued());
        }
        final id = uuid.v4();
        final now = _now();
        await tx.execute(
          'INSERT INTO fines (id, org_id, membership_id, alert_id, reason, '
          'note, amount_minor, currency, status, created_at) '
          "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'active', ?)",
          [
            id,
            draft.orgId,
            draft.membershipId,
            alertId,
            draft.reason.code,
            draft.note,
            draft.amount.amountMinor,
            draft.amount.currency.code,
            now,
          ],
        );
        if (alertId != null) {
          await tx.execute(
            'UPDATE alerts SET resolved_at = ?, resolved_by = ? WHERE id = ?',
            [now, _currentUserId(), alertId],
          );
        }
        return Ok(id);
      });

  @override
  Future<void> cancel(String fineId) async {
    await _db.execute(
      "UPDATE fines SET status = 'cancelled', cancelled_at = ? "
      "WHERE id = ? AND status = 'active'",
      [_now(), fineId],
    );
  }
}
