import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sync/data/sync_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('токен истёк, пока приложение было закрыто: подключаемся', () {
    final gate = SyncGate();
    expect(gate.next(AuthChangeEvent.initialSession, null), SyncStep.stay);
    expect(gate.next(AuthChangeEvent.tokenRefreshed, 'u1'), SyncStep.connect);
    // Плановое обновление токена соединение не рвёт.
    expect(gate.next(AuthChangeEvent.tokenRefreshed, 'u1'), SyncStep.stay);
  });

  test('вышел и вошёл снова: отключаемся и подключаемся заново', () {
    final gate = SyncGate();
    expect(gate.next(AuthChangeEvent.signedIn, 'u1'), SyncStep.connect);
    expect(gate.next(AuthChangeEvent.signedOut, null), SyncStep.disconnect);
    expect(gate.next(AuthChangeEvent.signedIn, 'u1'), SyncStep.connect);
  });
}
