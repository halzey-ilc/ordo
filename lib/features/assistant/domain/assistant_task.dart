import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/sales/domain/shift.dart';

/// Поручение, которое помощник понял из фразы.
@immutable
sealed class AssistantTask {
  const new();

  /// Разбирает фразу правилами, прямо на телефоне: без интернета и без
  /// отправки данных магазина куда-либо.
  factory parse(String phrase) {
    final text = phrase.toLowerCase().replaceAll('ё', 'е').trim();
    if (text.isEmpty) return const UnknownTask();
    bool has(List<String> stems) => stems.any(text.contains);

    if (has(const ['открой', 'перейди', 'зайди'])) {
      if (AssistantSection.find(text) case final section?) {
        return OpenTask(section);
      }
    }
    if (has(const ['обойди', 'обход', 'проверь магазин', 'проверь все'])) {
      return const CheckupTask();
    }
    if (has(const ['расход', 'потратил'])) {
      final sum = numberIn(text);
      return sum == null || sum == 0
          ? const UnknownTask()
          : ExpenseTask(Money.major(sum, Currency.kgs), _expense(text));
    }
    if (has(const ['уцени', 'снизь']) && text.contains('залеж')) {
      return StalePriceTask((numberIn(text) ?? 5).clamp(1, 30));
    }
    if (text.contains('цен') &&
        has(const ['поставь', 'измени', 'смени', 'установи'])) {
      return _price(text);
    }
    if (has(const ['приход', 'партию', 'накладн', 'прими товар'])) {
      return const ReceiptTask();
    }
    if (has(const ['закаж', 'заказать', 'заканчив', 'кончает', 'закупи'])) {
      return const OrderTask();
    }
    if (has(const ['штраф', 'оштраф'])) return const FinesTask();
    if (has(const ['долг', 'должник', 'просроч', 'рассроч'])) {
      return const DebtsTask();
    }
    final asksStock = has(const [
      'остал',
      'есть ли',
      'в наличии',
      'сколько ст',
    ]);
    final asksMoney = has(const [
      'выручк',
      'прибыл',
      'заработ',
      'сколько прод',
      'как прош',
      'как дела',
      'итог',
    ]);
    if (asksMoney && !asksStock) return RevenueTask(days: _days(text));
    if (has(const ['отложи', 'забронир', 'придержи'])) {
      final query = _product(text);
      return query.isEmpty ? const UnknownTask() : HoldTask(query);
    }
    final query = _product(text);
    if (query.isEmpty) return const UnknownTask();
    if (has(const ['продай', 'продаж', 'оформи', 'в чек', 'пробей'])) {
      return SellTask(query);
    }
    return FindTask(query);
  }

  static ExpenseCategory _expense(String text) {
    const stems = {
      ExpenseCategory.taxi: ['такси', 'доставк'],
      ExpenseCategory.rent: ['аренд'],
      ExpenseCategory.salary: ['зарплат', 'аванс'],
      ExpenseCategory.utilities: ['свет', 'коммунал', 'интернет', 'вода'],
      ExpenseCategory.supplies: ['пакет', 'расходник', 'канцеляр'],
    };
    for (final MapEntry(:key, :value) in stems.entries) {
      if (value.any(text.contains)) return key;
    }
    return ExpenseCategory.other;
  }

  /// «Поставь цену iPhone 13 52 000»: последнее число — цена, остальное —
  /// товар. Одно число без товара или товар без цены не угадываем.
  static AssistantTask _price(String text) {
    final tail = RegExp(
      r'(\d{1,3}(?: \d{3})+|\d+)\s*(?:тыс\S*)?\s*(?:сом\S*)?\s*$',
    ).firstMatch(text);
    if (tail == null) return const UnknownTask();
    final sum = numberIn(tail.group(0)!)!;
    final query = _product(text.substring(0, tail.start));
    return query.isEmpty || sum == 0
        ? const UnknownTask()
        : PriceTask(query, Money.major(sum, Currency.kgs));
  }

  /// Меняет данные магазина или обходит его целиком: только в «Турбо».
  bool get needsTurbo => switch (this) {
    CheckupTask() || ExpenseTask() || PriceTask() || StalePriceTask() => true,
    _ => false,
  };

  static int _days(String text) {
    if (text.contains('месяц')) return 30;
    if (text.contains('недел')) return 7;
    return 1;
  }

  /// Слова поручения, которые не относятся к названию товара.
  static const _noise = {
    'продай', 'продажу', 'продажа', 'продаж', 'оформи', 'оформить', //
    'пробей', 'добавь', 'положи', 'найди', 'найти', 'покажи', 'есть', //
    'ли', 'сколько', 'стоит', 'стоят', 'осталось', 'остался', 'остались', //
    'остаток', 'остатки', 'наличии', 'в', 'на', 'у', 'нас', 'мне', 'мой', //
    'сам', 'сейчас', 'чек', 'новую', 'один', 'одну', 'цена', 'цену', //
    'пожалуйста', 'штук', 'шт', 'складе', 'склад', 'и', 'по', 'за', //
    'поставь', 'измени', 'смени', 'установи', //
    'наличные', 'наличными', 'гб', 'gb', 'отложи', 'отложить', //
    'забронируй', 'забронировать', 'придержи', 'напиши', 'ей', 'ему', //
    'для', 'клиенту',
  };

  static String _product(String text) => text
      .split(RegExp(r'[\s,.!?;:«»"]+'))
      .where((word) => word.isNotEmpty && !_noise.contains(word))
      .join(' ');
}

/// «Оформи продажу iPhone 15».
final class SellTask extends AssistantTask {
  const new(this.query);

  final String query;
}

/// «Отложи iPhone 15 Жанаре». Имя в [query] последним словом: где кончается
/// товар, видно только по каталогу.
final class HoldTask extends AssistantTask {
  const new(this.query);

  final String query;
}

/// «Есть ли Galaxy S24», «сколько стоит чехол».
final class FindTask extends AssistantTask {
  const new(this.query);

  final String query;
}

/// «Как прошла неделя».
final class RevenueTask extends AssistantTask {
  const new({required this.days});

  final int days;
}

/// «Кто должен».
final class DebtsTask extends AssistantTask {
  const new();
}

/// «Кого оштрафовали».
final class FinesTask extends AssistantTask {
  const new();
}

/// «Что заказать?».
final class OrderTask extends AssistantTask {
  const new();
}

/// «Открой склад».
final class OpenTask extends AssistantTask {
  const new(this.section);

  final AssistantSection section;
}

/// «Проверь магазин»: касса, тревоги, долги, запасы — одним обходом.
final class CheckupTask extends AssistantTask {
  const new();
}

/// «Запиши расход 500 на такси».
final class ExpenseTask extends AssistantTask {
  const new(this.amount, this.category);

  final Money amount;
  final ExpenseCategory category;
}

/// «Поставь цену iPhone 13 52000».
final class PriceTask extends AssistantTask {
  const new(this.query, this.price);

  final String query;
  final Money price;
}

/// «Уцени залежавшееся на 5%».
final class StalePriceTask extends AssistantTask {
  const new(this.percent);

  final int percent;
}

/// «Прими партию».
final class ReceiptTask extends AssistantTask {
  const new();
}

/// Не понял: честно говорим об этом и подсказываем, что умеем.
final class UnknownTask extends AssistantTask {
  const new();
}
