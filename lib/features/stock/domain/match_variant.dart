import 'package:ordo/features/stock/domain/stock.dart';

/// Цвета на коробках печатают по-английски, а в каталоге их пишут по-русски.
const _colors = {
  'black': 'черн',
  'white': 'бел',
  'blue': 'син',
  'green': 'зелен',
  'pink': 'розов',
  'yellow': 'желт',
  'purple': 'фиолет',
  'red': 'красн',
  'gray': 'сер',
  'grey': 'сер',
  'silver': 'серебр',
  'gold': 'золот',
  'titanium': 'титан',
  'natural': 'натур',
};

List<String> _words(String text) => [
  for (final m in RegExp(
    '[a-zа-я]+|[0-9]+',
  ).allMatches(text.toLowerCase().replaceAll('ё', 'е')))
    m[0]!,
];

/// Какой товар каталога напечатан на наклейке. Все слова модели обязаны быть
/// в тексте; из подходящих берём самую длинную модель («15 Pro», а не «15»)
/// и вариант, у которого совпало больше слов. `null` — уверенности нет.
StockVariant? matchVariant(String text, List<StockVariant> variants) {
  final words = _words(text);
  final found = {...words, for (final w in words) ?_colors[w]};
  bool has(String word) =>
      found.contains(word) ||
      _colors.values.any(
        (stem) => word.startsWith(stem) && found.contains(stem),
      );

  StockVariant? best;
  var bestScore = (-1, -1);
  var tie = false;
  for (final variant in variants) {
    final model = _words(variant.productName);
    if (model.isEmpty || !model.every(has)) continue;
    final details = _words(variant.variantName).where(has).length;
    final score = (model.length, details);
    final better =
        score.$1 > bestScore.$1 ||
        (score.$1 == bestScore.$1 && score.$2 > bestScore.$2);
    if (better) {
      best = variant;
      bestScore = score;
      tie = false;
    } else if (score == bestScore) {
      tie = true;
    }
  }
  // Два варианта подходят одинаково: выбирает человек.
  return tie ? null : best;
}
