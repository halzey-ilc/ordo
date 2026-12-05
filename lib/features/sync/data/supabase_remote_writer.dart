import 'dart:convert';

import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Запись через PostgREST. Права проверяет RLS на сервере.
final class SupabaseRemoteWriter implements RemoteWriter {
  const new(this._client);

  final SupabaseClient _client;

  @override
  Future<void> upsert(String table, Map<String, Object?> row) =>
      _guard(() => _client.from(table).upsert(row));

  @override
  Future<void> update(String table, String id, Map<String, Object?> changes) =>
      _guard(() => _client.from(table).update(changes).eq('id', id));

  @override
  Future<void> delete(String table, String id) =>
      _guard(() => _client.from(table).delete().eq('id', id));

  @override
  Future<void> call(String function, Map<String, Object?> payload) =>
      _guard(() => _client.rpc<Object?>(function, params: {'p': payload}));

  Future<void> _guard(Future<Object?> Function() call) async {
    try {
      await call();
    } on PostgrestException catch (e) {
      throw RemoteWriteException(code: e.code, message: e.message);
    }
  }
}

/// Отвергнутые операции лежат в локальной таблице и не уходят на сервер.
final class LocalRejectionStore implements RejectionStore {
  const new(this._db);

  final PowerSyncDatabase _db;

  @override
  Future<void> save(CrudEntry entry, RemoteWriteException error) async {
    await _db.execute(
      'INSERT INTO $uploadRejectionsTable (id, table_name, op, row_id, '
      'data, error_code, error_message, created_at) '
      'VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)',
      [
        entry.table,
        entry.op.toJson(),
        entry.id,
        jsonEncode(entry.opData),
        error.code,
        error.message,
        DateTime.now().toUtc().toIso8601String(),
      ],
    );
  }
}
