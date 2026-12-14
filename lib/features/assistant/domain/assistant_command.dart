import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/catalog/domain/price_edit.dart';
import 'package:ordo/features/sales/domain/shift.dart';

/// Раздел приложения, который помощник открывает сам.
enum AssistantSection {
  stock,
  cashier,
  receipt,
  money,
  chats,
  analytics,
  reports,
  people,
  market,
  torg,
  settings;

  /// Основы слов, по порядку: «склад» раньше общих слов.
  static const Map<AssistantSection, List<String>> _stems = {
    stock: ['склад', 'товар', 'остатк'],
    receipt: ['приход', 'приемк'],
    cashier: ['касс', 'продаж'],
    money: ['деньг', 'долг', 'расход'],
    chats: ['чат', 'сообщен', 'переписк'],
    analytics: ['аналитик'],
    reports: ['отчет'],
    people: ['люд', 'команд', 'сотрудник', 'продавц', 'смен'],
    torg: ['торг'],
    market: ['маркет', 'витрин'],
    settings: ['настройк'],
  };

  static AssistantSection? find(String text) {
    for (final MapEntry(:key, :value) in _stems.entries) {
      if (value.any(text.contains)) return key;
    }
    return null;
  }
}

/// Изменение, которое помощник подготовил. Записывается только после «да».
@immutable
sealed class AssistantChange {
  const new();
}

final class ExpenseChange extends AssistantChange {
  const new({required this.category, required this.amount, this.note});

  final ExpenseCategory category;
  final Money amount;
  final String? note;
}

final class PriceChange extends AssistantChange {
  const new(this.edits);

  final List<PriceEdit> edits;
}

/// Что увидел помощник, обойдя магазин.
@immutable
final class AssistantCheckup {
  const new({
    this.cashOk,
    this.alerts = 0,
    this.overdue = 0,
    this.overdueSum = const Money.zero(Currency.kgs),
    this.runningOut = 0,
    this.stale = 0,
  });

  /// `null` — смену не закрывали, сверять нечего.
  final bool? cashOk;
  final int alerts;
  final int overdue;
  final Money overdueSum;
  final int runningOut;
  final int stale;

  bool get allGood =>
      (cashOk ?? false) &&
      alerts == 0 &&
      overdue == 0 &&
      runningOut == 0 &&
      stale == 0;
}

/// Первое число фразы: «1 500», «5 тысяч», «12тыс». [last] — последнее.
int? numberIn(String text, {bool last = false}) {
  final all = RegExp(r'(\d{1,3}(?: \d{3})+|\d+)\s*(тыс)?').allMatches(text);
  if (all.isEmpty) return null;
  final match = last ? all.last : all.first;
  final value = int.parse(match.group(1)!.replaceAll(' ', ''));
  return match.group(2) == null ? value : value * 1000;
}

/// «Проверь магазин и открой склад» — два поручения по порядку. Делим
/// только перед глаголом: «отложи чехол и стекло» остаётся одним.
List<String> splitPhrase(String phrase) => [
  for (final part in phrase.split(
    RegExp(
      r'(?:\s*;\s*|,?\s+(?:и\s+)?(?:затем|потом)\s+|,?\s+и\s+|,\s*)'
      '(?=(?:открой|проверь|посчитай|покажи|запиши|продай|отложи|оформи|'
      r'поставь|уцени|найди|прими|закажи)(?:[^а-яё]|$))',
      caseSensitive: false,
    ),
  ))
    if (part.trim().isNotEmpty) part.trim(),
];
