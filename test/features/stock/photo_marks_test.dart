import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';

PhotoCodes _photo(Size size) => PhotoCodes(
  path: '',
  imeis: const [],
  barcodes: const [],
  text: '',
  size: size,
  lines: const [
    (text: 'IMEI 490154203237518', box: Rect.fromLTRB(100, 200, 900, 240)),
    (text: 'Made in China', box: Rect.fromLTRB(100, 300, 400, 340)),
  ],
);

void main() {
  test('обводится строка с IMEI, в долях снимка', () {
    expect(_photo(const Size(1000, 2000)).marks(null), [
      const Rect.fromLTRB(0.1, 0.1, 0.9, 0.12),
    ]);
  });

  test('размер не сошёлся с разметкой — рамок нет', () {
    expect(_photo(const Size(500, 2000)).marks(null), isEmpty);
    expect(_photo(Size.zero).marks(null), isEmpty);
  });
}
