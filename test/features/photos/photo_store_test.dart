import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/photos/data/photo_store.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

final class _FakeRemote implements PhotoRemote {
  final uploaded = <String, Uint8List>{};
  final stored = <String, Uint8List>{};
  bool offline = false;
  int downloads = 0;

  @override
  Future<void> upload(String path, Uint8List bytes) async {
    if (offline) throw const SocketException('нет сети');
    uploaded[path] = bytes;
  }

  @override
  Future<Uint8List> download(String path) async {
    downloads++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (offline) throw const SocketException('нет сети');
    final bytes = stored[path];
    if (bytes == null) throw StateError('нет файла');
    return bytes;
  }
}

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late _FakeRemote remote;
  late PhotoStore store;
  var ids = 0;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_photo_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    remote = _FakeRemote();
    ids = 0;
    store = PhotoStore(
      db: db,
      remote: remote,
      root: () async => Directory('${dir.path}/photos'),
      newId: () => 'id-${++ids}',
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<int> queued() async =>
      (await db.get('SELECT count(*) AS n FROM $photoUploadsTable'))['n']!
          as int;

  test(
    'снято без сети: фото сразу на телефоне, уходит при появлении сети',
    () async {
      remote.offline = true;
      final bytes = Uint8List.fromList([1, 2, 3]);
      final path = await store.add(orgId: 'org', productId: 'p1', bytes: bytes);
      expect(path, matches(RegExp(r'^org/p1/id-\d+\.jpg$')));
      await store.uploadPending();
      expect(await queued(), 1);
      expect((await store.file(path))!.readAsBytesSync(), bytes);

      remote.offline = false;
      await store.uploadPending();
      expect(remote.uploaded[path], bytes);
      expect(await queued(), 0);
    },
  );

  test('чужое фото скачивается один раз и дальше берётся с диска', () async {
    remote.stored['org/p2/x.jpg'] = Uint8List.fromList([9, 9]);
    final files = await Future.wait([
      store.file('org/p2/x.jpg'),
      store.file('org/p2/x.jpg'),
      store.file('org/p2/x.jpg'),
    ]);
    expect(files.every((f) => f != null), isTrue);
    expect(remote.downloads, 1);

    remote.offline = true;
    expect((await store.file('org/p2/x.jpg'))!.readAsBytesSync(), [9, 9]);
    expect(remote.downloads, 1);
  });

  test('нет сети и нет в кэше — заглушка, без битого файла', () async {
    remote.offline = true;
    expect(await store.file('org/p3/y.jpg'), isNull);
    expect(File('${dir.path}/photos/org/p3/y.jpg').existsSync(), isFalse);
  });

  test('исчезнувшие голосовые стираются, живые и свежие остаются', () async {
    remote.offline = true;
    final gone = await store.save('chat', Uint8List(1), extension: 'm4a');
    final live = await store.save('chat', Uint8List(1), extension: 'm4a');
    final fresh = await store.save('chat', Uint8List(1), extension: 'm4a');
    final old = DateTime.now().subtract(const Duration(hours: 2));
    for (final path in [gone, live]) {
      (await store.file(path))!.setLastModifiedSync(old);
    }

    await store.forgetExcept('chat', {live});

    expect(store.peek(gone), isNull);
    expect(File('${dir.path}/photos/$gone').existsSync(), isFalse);
    expect(store.peek(live), isNotNull);
    expect(store.peek(fresh), isNotNull);
    // Стёртый файл больше не уйдёт на сервер.
    expect(await queued(), 2);
  });
}
