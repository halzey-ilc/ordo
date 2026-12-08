import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:ordo/features/sync/presentation/rejections_sheet.dart';
import 'package:ordo/features/sync/presentation/sync_status_bar.dart';
import 'package:ordo/l10n/generated/app_localizations_ru.dart';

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

  testWidgets('отказ сервера виден первым', (tester) async {
    await expectLabel(
      tester,
      const SyncState(
        isOnline: false,
        hasSynced: true,
        pendingUploads: 2,
        rejected: 1,
      ),
      'Сервер не принял операций: 1',
    );
  });

  test('вид отвергнутой операции', () {
    final l10n = AppLocalizationsRu();
    expect(
      rejectionLabel(l10n, documentOutboxTable, '{"kind": "refund"}'),
      'Возврат',
    );
    expect(rejectionLabel(l10n, 'alerts', null), 'Изменение данных');
  });

  testWidgets('офлайн с неотправленными изменениями', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: false, hasSynced: true, pendingUploads: 2),
      'Сохранено на телефоне: 2. Отправим, когда появится связь',
    );
  });

  testWidgets('офлайн без очереди', (tester) async {
    await expectLabel(
      tester,
      const SyncState(isOnline: false, hasSynced: true, pendingUploads: 0),
      'Без сети, всё сохраняется на телефоне',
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
