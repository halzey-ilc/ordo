import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';

void main() {
  test('числа во фразе: пробелы, «тыс», первое и последнее', () {
    expect(numberIn('расход такси 1 500'), 1500);
    expect(numberIn('аренда 5 тысяч'), 5000);
    expect(numberIn('скидка 12тыс'), 12000);
    expect(numberIn('с 100 до 300', last: true), 300);
    expect(numberIn('без чисел'), isNull);
  });

  test('раздел по словам: склад раньше общих слов', () {
    expect(
      AssistantSection.find('покажи остатки на складе'),
      AssistantSection.stock,
    );
    expect(AssistantSection.find('открой кассу'), AssistantSection.cashier);
    expect(
      AssistantSection.find('кто должен по долгам'),
      AssistantSection.money,
    );
    expect(AssistantSection.find('какая погода'), isNull);
  });

  test('всё хорошо, только если кассу сверили и тревог нет', () {
    expect(const AssistantCheckup(cashOk: true).allGood, isTrue);
    expect(
      const AssistantCheckup().allGood,
      isFalse,
      reason: 'смену не закрывали',
    );
    expect(const AssistantCheckup(cashOk: true, stale: 1).allGood, isFalse);
    expect(
      const AssistantCheckup(
        cashOk: true,
        overdue: 1,
        overdueSum: Money(100, Currency.kgs),
      ).allGood,
      isFalse,
    );
  });
}
