import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/market/domain/market.dart';

void main() {
  test('магазин открыт между часами, закрытие не входит', () {
    const hours = ShopHours(opens: '10:00', closes: '20:30');
    expect(hours.isOpen(DateTime(2026, 12, 12, 9, 59)), isFalse);
    expect(hours.isOpen(DateTime(2026, 12, 12, 10)), isTrue);
    expect(hours.isOpen(DateTime(2026, 12, 12, 20, 30)), isFalse);
  });

  test('работа за полночь', () {
    const hours = ShopHours(opens: '18:00', closes: '02:00');
    expect(hours.isOpen(DateTime(2026, 12, 12, 1)), isTrue);
    expect(hours.isOpen(DateTime(2026, 12, 12, 12)), isFalse);
  });
}
