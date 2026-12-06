import 'package:logging/logging.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/audit/domain/audit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('audit');

/// Вызов серверной функции; в тестах подменяется.
typedef AuditRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// Журнал действий: читается онлайн страницами, на телефоне не хранится —
/// в нём полные строки до и после каждого изменения.
final class AuditRepository {
  const new(this._rpc);

  factory supabase(SupabaseClient client) => AuditRepository(
    (function, params) => client.rpc<Object?>(function, params: params),
  );

  final AuditRpc _rpc;

  static const pageSize = 50;

  /// Записи организации, новые сверху. [before] — время последней
  /// показанной записи: следующая страница.
  Future<Result<List<AuditEntry>, AuditFailure>> page(
    String orgId, {
    DateTime? before,
  }) async {
    try {
      final data = await _rpc('audit_feed', {
        'p_org': orgId,
        'p_before': ?before?.toUtc().toIso8601String(),
        'p_limit': pageSize,
      });
      return Ok([
        for (final row in data as List<Object?>? ?? const [])
          if (row is Map) ?AuditEntry.fromJson(row.cast<String, Object?>()),
      ]);
    } on PostgrestException catch (e) {
      _log.info('audit_feed: ${e.message}');
      return e.code == '42501'
          ? const Err(AuditNotAllowed())
          : const Err(AuditOffline());
    } on Exception catch (e) {
      _log.info('audit_feed: нет связи', e);
      return const Err(AuditOffline());
    }
  }
}
