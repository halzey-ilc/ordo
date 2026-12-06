import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/audit/data/audit_repository.dart';
import 'package:ordo/features/audit/domain/audit.dart';
import 'package:ordo/features/audit/presentation/audit_screen.dart';

void main() {
  test('страница журнала: записи, поля, курсор', () async {
    Map<String, Object?>? sent;
    final repository = AuditRepository((function, params) async {
      sent = params;
      return [
        {
          'id': 'a1',
          'created_at': '2026-12-07T09:00:00Z',
          'action': 'update',
          'entity': 'product_variants',
          'actor': 'Айбек',
          'changes': {
            'sale_price_minor': [6799000, 6500000],
          },
        },
        {'id': 'broken'},
      ];
    });

    final page = (await repository.page(
      'o1',
      before: DateTime.utc(2026, 12, 8),
    )).valueOrNull!;
    expect(sent?['p_org'], 'o1');
    expect(sent?['p_before'], '2026-12-08T00:00:00.000Z');
    expect(page, hasLength(1));
    final change = page.single.changes['sale_price_minor']!;
    expect(
      auditChange('update', 'sale_price_minor', change),
      matches(RegExp(r'67\s990.*65\s000')),
    );
  });

  test('без связи — понятная ошибка', () async {
    final repository = AuditRepository(
      (_, _) async => throw Exception('offline'),
    );
    expect((await repository.page('o1')).failureOrNull, isA<AuditOffline>());
  });
}
