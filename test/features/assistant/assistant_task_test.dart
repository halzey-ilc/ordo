import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/assistant/domain/assistant_briefing.dart';
import 'package:ordo/features/assistant/domain/assistant_task.dart';

void main() {
  test('продажа: товар отделён от слов поручения', () {
    final task = AssistantTask.parse('Оформи продажу iPhone 15 128 ГБ');
    expect(task, isA<SellTask>());
    expect((task as SellTask).query, 'iphone 15 128');
  });

  test('наличие и цена — поиск, а не выручка', () {
    for (final phrase in [
      'Есть ли Galaxy S24?',
      'сколько осталось Galaxy S24',
      'Сколько стоит Galaxy S24',
    ]) {
      final task = AssistantTask.parse(phrase);
      expect(task, isA<FindTask>(), reason: phrase);
      expect((task as FindTask).query, 'galaxy s24', reason: phrase);
    }
  });

  test('выручка за период', () {
    int days(String phrase) =>
        (AssistantTask.parse(phrase) as RevenueTask).days;
    expect(days('Сколько продали сегодня?'), 1);
    expect(days('Как прошла неделя?'), 7);
    expect(days('Прибыль за месяц'), 30);
  });

  test('отложить: товар и имя остаются вместе', () {
    final task = AssistantTask.parse('Отложи iPhone 15 Жанаре и напиши ей');
    expect((task as HoldTask).query, 'iphone 15 жанаре');
  });

  test('штрафы', () {
    expect(AssistantTask.parse('Кого оштрафовали?'), isA<FinesTask>());
  });

  test('долги и приход', () {
    expect(AssistantTask.parse('Кто просрочил долг?'), isA<DebtsTask>());
    expect(AssistantTask.parse('Прими партию по фото'), isA<ReceiptTask>());
  });

  test('пустая фраза и одни служебные слова — не понял', () {
    expect(AssistantTask.parse('  '), isA<UnknownTask>());
    expect(AssistantTask.parse('оформи продажу'), isA<UnknownTask>());
  });

  test('заказ поставщику', () {
    for (final phrase in ['Что заказать?', 'Что заканчивается?']) {
      expect(AssistantTask.parse(phrase), isA<OrderTask>(), reason: phrase);
    }
  });

  test('отложить до 18:00, а поздно вечером — до завтра', () {
    expect(holdUntil(DateTime(2026, 12, 12, 12)), DateTime(2026, 12, 12, 18));
    expect(
      holdUntil(DateTime(2026, 12, 12, 17, 30)),
      DateTime(2026, 12, 13, 18),
    );
    expect(holdUntil(DateTime(2026, 12, 31, 20)), DateTime(2027, 1, 1, 18));
  });
}
