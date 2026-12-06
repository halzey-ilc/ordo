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

/// Хранилище живёт всё время работы приложения: раз в минуту досылает
/// фото, снятые без сети.
@Riverpod(keepAlive: true)
PhotoStore photoStore(Ref ref) {
  final store = PhotoStore(
    db: ref.watch(powerSyncDatabaseProvider),
    remote: SupabasePhotoRemote(ref.watch(supabaseClientProvider)),
    root: _photosDir,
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
