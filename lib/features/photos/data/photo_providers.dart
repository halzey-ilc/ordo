import 'dart:async';
import 'dart:io';

import 'package:ordo/features/photos/data/photo_store.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart' show uuid;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_providers.g.dart';

Future<Directory> _photosDir() async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/photos');

Future<Directory> _chatDir() async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/chat');

Future<Directory> _unitDir() async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/units');

Future<Directory> _avatarDir() async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/avatars');

/// Хранилище живёт всё время работы приложения: раз в минуту досылает
/// фото, снятые без сети.
@Riverpod(keepAlive: true)
PhotoStore photoStore(Ref ref) => _store(ref, photoBucket, _photosDir);

/// Фото из переписки: свой закрытый бакет и своя папка.
@Riverpod(keepAlive: true)
PhotoStore chatPhotoStore(Ref ref) => _store(ref, chatBucket, _chatDir);

/// Фото конкретных телефонов: закрытый бакет, на коробке виден весь IMEI.
@Riverpod(keepAlive: true)
PhotoStore unitPhotoStore(Ref ref) => _store(ref, unitBucket, _unitDir);

/// Фото людей и групп.
@Riverpod(keepAlive: true)
PhotoStore avatarStore(Ref ref) => _store(ref, avatarBucket, _avatarDir);

PhotoStore _store(Ref ref, String bucket, Future<Directory> Function() root) {
  final store = PhotoStore(
    bucket: bucket,
    db: ref.watch(powerSyncDatabaseProvider),
    remote: SupabasePhotoRemote(
      ref.watch(supabaseClientProvider),
      bucket: bucket,
    ),
    root: root,
    newId: uuid.v4,
  );
  final timer = Timer.periodic(
    const Duration(minutes: 1),
    (_) => unawaited(store.uploadPending()),
  );
  ref.onDispose(timer.cancel);
  unawaited(store.uploadPending());
  return store;
}
