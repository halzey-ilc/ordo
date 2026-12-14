import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

final _log = Logger('sync.upload');

/// Ошибка записи на сервер. [code] — SQLSTATE Postgres; `null` для ошибок
/// сети и транспорта.
final class RemoteWriteException implements Exception {
  const new({required this.message, this.code});

  final String? code;
  final String message;

  /// Повтор не поможет: данные нарушают ограничение или права. Сетевые
  /// ошибки и ошибки сервера к ним не относятся и повторяются.
  bool get isPermanent {
    final value = code;
    return value != null && _permanentCodes.any((re) => re.hasMatch(value));
  }

  static final _permanentCodes = [
    RegExp(r'^22...$'), // данные: неверный тип, выход за диапазон
    RegExp(r'^23...$'), // ограничения: not null, внешний ключ, уникальность
    RegExp(r'^42501$'), // нет прав: RLS
    RegExp(r'^P0001$'), // raise exception в триггере
  ];

  @override
  String toString() => 'RemoteWriteException($code): $message';
}

/// Запись строк на сервер. Реализация — PostgREST Supabase.
abstract interface class RemoteWriter {
  /// Вставка или замена по `id`. Повтор той же операции не создаёт дубль.
  Future<void> upsert(String table, Map<String, Object?> row);

  Future<void> update(String table, String id, Map<String, Object?> changes);

  Future<void> delete(String table, String id);

  /// Вызов серверной функции с одним аргументом `p` (документ целиком).
  Future<void> call(String function, Map<String, Object?> payload);
}

/// Хранилище операций, которые сервер отверг окончательно.
abstract interface class RejectionStore {
  Future<void> save(CrudEntry entry, RemoteWriteException error);
}

/// Отправляет локальные изменения на сервер по одной транзакции.
///
/// Идемпотентность: каждая строка создаётся с `id` на устройстве, поэтому
/// повтор транзакции после обрыва связи — это upsert тех же строк, а не
/// новые записи.
final class CrudUploader {
  const new(this._writer, this._rejections);

  final RemoteWriter _writer;
  final RejectionStore _rejections;

  /// Временная ошибка пробрасывается: PowerSync повторит транзакцию позже,
  /// она остаётся в очереди. Окончательная ошибка не блокирует очередь:
  /// операция сохраняется в [RejectionStore], остальные отправляются.
  Future<void> upload(CrudTransaction transaction) async {
    // Транзакция с документом: строки рядом с ним — локальная копия для
    // мгновенного экрана. На сервер уходит только документ, сервер сам
    // запишет все строки одним вызовом.
    final documents = [
      for (final entry in transaction.crud)
        if (entry.table == documentOutboxTable) entry,
    ];
    final entries = documents.isEmpty ? transaction.crud : documents;
    for (final entry in entries) {
      try {
        await _apply(entry);
      } on RemoteWriteException catch (error) {
        if (!error.isPermanent) rethrow;
        _log.severe(
          'Сервер отверг операцию, сохранена локально: $entry',
          error,
        );
        await _rejections.save(entry, error);
      }
    }
    await transaction.complete();
  }

  Future<void> _apply(CrudEntry entry) {
    if (entry.table == documentOutboxTable) return _sendDocument(entry);
    return switch (entry.op) {
      UpdateType.put => _writer.upsert(entry.table, {
        ...decodeJsonColumns(entry.opData),
        'id': entry.id,
      }),
      UpdateType.patch => _writer.update(
        entry.table,
        entry.id,
        decodeJsonColumns(entry.opData),
      ),
      UpdateType.delete => _writer.delete(entry.table, entry.id),
    };
  }

  /// Вид документа → серверная функция. Чужой вид не отправляем: это
  /// ошибка программы, а не данных.
  static const documentFunctions = {
    'receipt': 'post_receipt',
    'sale': 'post_sale',
    'debt_payment': 'pay_debt',
    'shift_open': 'post_shift_open',
    'shift_close': 'post_shift_close',
    'refund': 'post_refund',
    'exchange': 'post_exchange',
    'expense': 'post_expense',
    'transfer': 'post_transfer',
    'transfer_receive': 'post_transfer_receive',
    'write_off': 'post_write_off',
    'inventory': 'post_inventory',
    'chat_message': 'post_chat_message',
    'chat_read': 'chat_mark_read',
    'chat_hide': 'chat_hide',
    'chat_prefs': 'chat_prefs_set',
    'chat_react': 'chat_react',
    'chat_message_edit': 'chat_message_edit',
    'chat_message_delete': 'chat_message_delete',
    'unit_photo': 'post_unit_photo',
    'profile': 'update_my_profile',
  };

  Future<void> _sendDocument(CrudEntry entry) {
    final data = entry.opData ?? const {};
    final function = documentFunctions[data['kind']];
    if (function == null) {
      throw RemoteWriteException(
        code: 'P0001',
        message: 'Неизвестный документ: ${data['kind']}',
      );
    }
    final payload = jsonDecode(data['payload']! as String);
    return _writer.call(function, payload as Map<String, Object?>);
  }

  /// Колонки jsonb на сервере. На устройстве они текст; без разбора сервер
  /// сохранил бы строку '{"a":1}' вместо объекта.
  static const jsonColumns = {'attributes', 'permissions', 'options'};

  static Map<String, Object?> decodeJsonColumns(Map<String, Object?>? data) {
    if (data == null) return const {};
    return {
      for (final MapEntry(:key, :value) in data.entries)
        key: jsonColumns.contains(key) && value is String
            ? jsonDecode(value)
            : value,
    };
  }
}
