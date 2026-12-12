import 'package:meta/meta.dart';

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

/// «Прими партию».
final class ReceiptTask extends AssistantTask {
  const new();
}

/// Не понял: честно говорим об этом и подсказываем, что умеем.
final class UnknownTask extends AssistantTask {
  const new();
}
