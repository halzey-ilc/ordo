import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:ordo/features/sync/presentation/sync_status_bar.dart';

import '../../design_system/helpers.dart';

void main() {
  Future<void> expectLabel(
    WidgetTester tester,
    SyncState state,
    String label,
  ) async {
    await pumpOrdo(tester, SyncStatusView(state: state));
    expect(find.text(label), findsOneWidget);
  }

  testWidgets('офлайн с неотправленными изменениями', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: false, hasSynced: true, pendingUploads: 2),
      'Нет связи. Ждут отправки: 2',
    );
  });

  testWidgets('офлайн без очереди', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: false, hasSynced: true, pendingUploads: 0),
      'Нет связи, работаем локально',
    );
  });

  testWidgets('связь есть, идёт отправка', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: true, hasSynced: true, pendingUploads: 1),
      'Отправляем изменения: 1',
    );
  });

  testWidgets('первая загрузка', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: true, hasSynced: false, pendingUploads: 0),
      'Загружаем данные',
    );
  });

  testWidgets('всё синхронизировано', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: true, hasSynced: true, pendingUploads: 0),
      'Данные синхронизированы',
    );
  });
}
