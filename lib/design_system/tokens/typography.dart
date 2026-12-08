import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Шрифты и стили текста, система F.
///
/// Шрифт: SF Pro на iOS (системный), Inter на Android и остальных. Цифры
/// везде одной ширины (`tnum`): суммы не «прыгают» при обновлении.
/// Межстрочный 1,3–1,4, в списках вес 600 вместо 700 — меньше шума.
/// Минимальный размер текста 13 px.
abstract final class OrdoTypography {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Семейство шрифта: на iOS `null` — системный SF Pro, иначе Inter из
  /// assets/fonts/inter.
  static final String? family = defaultTargetPlatform == TargetPlatform.iOS
      ? null
      : 'Inter';

  /// Цифры одной ширины.
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle _ui(
    double size,
    double height,
    FontWeight weight, {
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    fontFeatures: _tabular,
    color: OrdoColors.graphite,
  );

  // Шкала системы F.

  /// Главная сумма экрана: выручка, итог чека.
  static final TextStyle display = _ui(40, 44, bold, letterSpacing: -1);

  /// Крупный заголовок экрана: «Сегодня», «Товары».
  static final TextStyle largeTitle = _ui(32, 38, bold, letterSpacing: -0.6);

  /// Ответ экрана: «Всё сходится».
  static final TextStyle title1 = _ui(24, 30, semibold, letterSpacing: -0.3);

  /// Заголовок шторки и раздела.
  static final TextStyle title2 = _ui(20, 26, semibold, letterSpacing: -0.2);

  /// Главная строка в группе, сумма в строке.
  static final TextStyle head = _ui(17, 22, semibold);

  /// Основной текст.
  static final TextStyle body = _ui(17, 24, regular);

  /// Строка списка.
  static final TextStyle callout = _ui(16, 22, regular);

  /// Подписи и кнопки поменьше.
  static final TextStyle subhead = _ui(15, 20, regular);

  /// Вторичная строка: «IMEI …4417 · вчера 18:20».
  static final TextStyle footnote = _ui(13, 18, regular);

  /// Цифры табло Ordo Торг: таймер, цены.
  static const TextStyle torgMono = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['Menlo', 'Courier'],
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w800,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.slashedZero()],
    color: OrdoColors.torgText,
  );

  // Имена, к которым привыкли экраны. Ведут на шкалу F.

  /// Итог чека, сумма на главной.
  static final TextStyle amountLarge = display;

  /// Суммы в шторках и карточках.
  static final TextStyle amountMedium = _ui(32, 38, bold, letterSpacing: -0.8);

  /// Суммы в строках списков.
  static final TextStyle amountSmall = head;

  /// Слово «ordo» рядом со знаком.
  static final TextStyle logo = _ui(24, 28, bold, letterSpacing: -1);

  static final TextStyle headline = title1;
  static final TextStyle title = title2;
  static final TextStyle subtitle = head;
  static final TextStyle bodySmall = subhead;
  static final TextStyle label = _ui(15, 20, semibold);
  static final TextStyle caption = _ui(13, 18, medium);
}
