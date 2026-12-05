import 'package:meta/meta.dart';

/// Состояние синхронизации, как его видит продавец.
@immutable
final class SyncState {
  const new({
    required this.isOnline,
    required this.hasSynced,
    required this.pendingUploads,
    this.lastSyncedAt,
  });

  /// Нет соединения и данных ещё не было: первый запуск без сети.
  const new initial()
    : this(isOnline: false, hasSynced: false, pendingUploads: 0);

  /// Соединение с сервером синхронизации установлено.
  final bool isOnline;

  /// Хотя бы одна полная загрузка данных уже прошла.
  final bool hasSynced;

  /// Изменения, которые ещё не дошли до сервера.
  final int pendingUploads;

  final DateTime? lastSyncedAt;

  bool get hasPendingUploads => pendingUploads > 0;

  @override
  bool operator ==(Object other) =>
      other is SyncState &&
      other.isOnline == isOnline &&
      other.hasSynced == hasSynced &&
      other.pendingUploads == pendingUploads &&
      other.lastSyncedAt == lastSyncedAt;

  @override
  int get hashCode =>
      Object.hash(isOnline, hasSynced, pendingUploads, lastSyncedAt);

  @override
  String toString() =>
      'SyncState(online: $isOnline, synced: $hasSynced, '
      'pending: $pendingUploads)';
}

/// Источник состояния синхронизации.
abstract interface class SyncStateRepository {
  /// Текущее состояние и все его изменения.
  Stream<SyncState> watch();
}
