import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/fines/domain/fine.dart';

/// Штрафы в локальной базе. Что видно, решают правила синхронизации:
/// руководителю — все, продавцу — только свои.
abstract interface class FineRepository {
  /// Новые сверху, вместе с отменёнными.
  Stream<List<Fine>> watchFines(String orgId, {required DateTime from});

  /// Чьих рук тревога: `memberships.id` продавца или `null`, если не ясно.
  Future<String?> suspectOf(String alertId);

  /// Назначает штраф и закрывает тревогу одной транзакцией.
  Future<Result<String, FineFailure>> issue(FineDraft draft);

  Future<void> cancel(String fineId);
}
