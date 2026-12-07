import 'dart:async';

import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:powersync/powersync.dart';

/// Соединяет статус PowerSync и размер очереди отправки (`ps_crud`).
final class PowerSyncSyncStateRepository implements SyncStateRepository {
  const new(this._db);

  final PowerSyncDatabase _db;

  @override
  Stream<SyncState> watch() {
    late StreamController<SyncState> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    var status = _db.currentStatus;
    var pending = 0;
    var rejected = 0;

    void emit() => controller.add(
      SyncState(
        isOnline: status.connected,
        hasSynced: status.hasSynced ?? false,
        pendingUploads: pending,
        lastSyncedAt: status.lastSyncedAt,
        rejected: rejected,
      ),
    );

    controller = StreamController<SyncState>(
      onListen: () {
        emit();
        subscriptions
          ..add(
            _db.statusStream.listen((value) {
              status = value;
              emit();
            }, onError: controller.addError),
          )
          ..add(
            _db
                .watch(
                  'SELECT count(*) AS n FROM ps_crud',
                  triggerOnTables: const ['ps_crud'],
                )
                .listen((rows) {
                  pending = rows.first['n'] as int;
                  emit();
                }, onError: controller.addError),
          )
          ..add(
            _db
                .watch(
                  'SELECT count(*) AS n FROM $uploadRejectionsTable',
                  triggerOnTables: const [uploadRejectionsTable],
                )
                .listen((rows) {
                  rejected = rows.first['n'] as int;
                  emit();
                }, onError: controller.addError),
          );
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream.distinct();
  }
}
