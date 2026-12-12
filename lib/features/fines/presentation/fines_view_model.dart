import 'package:ordo/features/fines/data/fine_providers.dart';
import 'package:ordo/features/fines/domain/fine.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fines_view_model.g.dart';

/// Штрафы с первого числа: столько же считает владелец в конце месяца.
@riverpod
Stream<List<Fine>> monthFines(Ref ref) {
  final location = ref.watch(currentLocationProvider);
  if (location == null) return Stream.value(const []);
  final now = DateTime.now();
  return ref
      .watch(fineRepositoryProvider)
      .watchFines(location.orgId, from: DateTime(now.year, now.month));
}
