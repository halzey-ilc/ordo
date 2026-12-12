import 'package:ordo/features/market/domain/market.dart';

/// Память из названия варианта: «128 ГБ, чёрный» -> «128 ГБ».
String? storageOf(String variantName) => RegExp(
  r'\d+\s*(?:ГБ|ТБ|GB|TB)',
  caseSensitive: false,
).firstMatch(variantName)?.group(0);

/// Другая память того же цвета. Нет такого цвета — самый дешёвый вариант
/// с этой памятью: лучше показать его, чем не переключиться.
MarketProduct? withStorage(
  List<MarketProduct> variants,
  MarketProduct current,
  String storage,
) {
  String color(MarketProduct p) => p.best.variantName
      .replaceFirst(storageOf(p.best.variantName) ?? '', '')
      .trim();
  final same = [
    for (final v in variants)
      if (storageOf(v.best.variantName) == storage) v,
  ];
  return same.where((v) => color(v) == color(current)).firstOrNull ??
      same.firstOrNull;
}
