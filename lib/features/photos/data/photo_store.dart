import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:logging/logging.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('photos');

/// Бакет фото товаров (миграция 0012).
const photoBucket = 'product-photos';

/// Хранилище файлов на сервере.
abstract interface class PhotoRemote {
  Future<void> upload(String path, Uint8List bytes);

  Future<Uint8List> download(String path);
}

final class SupabasePhotoRemote implements PhotoRemote {
  const new(this._client);

  final SupabaseClient _client;

  @override
  Future<void> upload(String path, Uint8List bytes) async {
    try {
      await _client.storage
          .from(photoBucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
    } on StorageException catch (e) {
      // Файл уже на сервере: прошлая попытка дошла, а ответ потерялся.
      if (e.statusCode == '409' || e.message.contains('exists')) return;
      rethrow;
    }
  }

  @override
  Future<Uint8List> download(String path) =>
      _client.storage.from(photoBucket).download(path);
}

/// Фото товаров: снимок сразу сохраняется на телефоне, а в хранилище уходит
/// из очереди — снять фото можно без сети. Скачанные фото кэшируются на
/// диске: путь неизменяем, поэтому кэш не устаревает и сеть нужна один раз.
final class PhotoStore {
  new({
    required this._db,
    required this._remote,
    required this._root,
    required this._newId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final PowerSyncDatabase _db;
  final PhotoRemote _remote;

  /// Папка фото в каталоге приложения.
  final Future<Directory> Function() _root;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Загрузки, которые уже идут: экраны с одним фото в десяти строках
  /// списка не должны скачивать его десять раз.
  final _inFlight = <String, Future<File?>>{};
  Future<void>? _upload;

  Future<File> _file(String path) async =>
      File('${(await _root()).path}/$path');

  /// Сохраняет снимок и ставит его в очередь. Возвращает путь для
  /// `products.photo_path`.
  Future<String> add({
    required String orgId,
    required String productId,
    required Uint8List bytes,
  }) async {
    final path = '$orgId/$productId/${_newId()}.jpg';
    final file = await _file(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    await _db.execute(
      'INSERT INTO $photoUploadsTable (id, path, created_at) VALUES (?, ?, ?)',
      [_newId(), path, _clock().toUtc().toIso8601String()],
    );
    unawaited(uploadPending());
    return path;
  }

  /// Файл фото на телефоне: из кэша или скачанный. `null` — нет сети и в
  /// кэше его нет; экран покажет заглушку и попробует в следующий раз.
  Future<File?> file(String path) {
    final running = _inFlight[path];
    if (running != null) return running;
    // Блок, а не стрелка: remove вернул бы саму загрузку, и whenComplete
    // ждал бы сам себя.
    final future = _fetch(path).whenComplete(() {
      if (_inFlight.remove(path) case final done?) unawaited(done);
    });
    return _inFlight[path] = future;
  }

  Future<File?> _fetch(String path) async {
    final file = await _file(path);
    if (file.existsSync()) return file;
    try {
      final bytes = await _remote.download(path);
      await file.parent.create(recursive: true);
      // Сначала во временный файл: оборванная загрузка не оставит битый
      // кэш, который потом будет показываться вечно.
      final tmp = File('${file.path}.part');
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(file.path);
      return file;
    } on Object catch (e) {
      _log.fine('Фото не скачано: $path', e);
      return null;
    }
  }

  /// Отправляет очередь. Ошибка сети оставляет фото в очереди.
  /// Второй вызов во время отправки ждёт ту же отправку, а не начинает
  /// параллельную: один файл не уйдёт дважды.
  Future<void> uploadPending() => _upload ??= _uploadAll().whenComplete(() {
    _upload = null;
  });

  Future<void> _uploadAll() async {
    try {
      final rows = await _db.getAll(
        'SELECT id, path FROM $photoUploadsTable ORDER BY created_at',
      );
      for (final row in rows) {
        final path = row['path']! as String;
        final file = await _file(path);
        if (file.existsSync()) {
          await _remote.upload(path, await file.readAsBytes());
        }
        await _db.execute('DELETE FROM $photoUploadsTable WHERE id = ?', [
          row['id'],
        ]);
      }
    } on Object catch (e) {
      _log.info('Фото отправятся позже', e);
    }
  }
}
