import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// Одна запись журнала: кто, когда, что сделал и какие поля поменял.
@immutable
final class AuditEntry {
  const new({
    required this.id,
    required this.at,
    required this.action,
    required this.entity,
    this.actor,
    this.entityId,
    this.changes = const {},
  });

  /// Разбирает запись из `audit_feed`. `null` — запись повреждена.
  static AuditEntry? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final at = DateTime.tryParse(json['created_at'] as String? ?? '');
    final action = json['action'];
    final entity = json['entity'];
    if (id is! String || at == null || action is! String || entity is! String) {
      return null;
    }
    final raw = json['changes'];
    return AuditEntry(
      id: id,
      at: at,
      action: action,
      entity: entity,
      actor: json['actor'] as String?,
      entityId: json['entity_id'] as String?,
      changes: {
        if (raw is Map)
          for (final MapEntry(:key, :value) in raw.entries)
            if (key is String && value is List && value.length == 2)
              key: (before: value[0], after: value[1]),
      },
    );
  }

  final String id;
  final DateTime at;

  /// insert, update, delete.
  final String action;

  /// Таблица: sales, product_variants, shifts…
  final String entity;

  /// Имя или телефон сотрудника; `null` — сервер (триггер, синхронизация).
  final String? actor;
  final String? entityId;

  /// Поле → значение до и после. У новой записи «до» пустое.
  final Map<String, ({Object? before, Object? after})> changes;
}

/// Почему лента не загрузилась.
sealed class AuditFailure extends Failure {
  const new();
}

/// Журнал читается только онлайн.
final class AuditOffline extends AuditFailure {
  const new();

  @override
  String get debugMessage => 'Журнал без связи';
}

final class AuditNotAllowed extends AuditFailure {
  const new();

  @override
  String get debugMessage => 'Журнал только руководителю';
}
