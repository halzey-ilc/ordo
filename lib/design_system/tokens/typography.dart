import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Шрифт и стили текста.
///
/// Onest: мягкая современная кириллица, хорошо читается мелко на дешёвых
/// экранах. Вшит в приложение, поэтому одинаков на всех телефонах и не
/// требует интернета. Минимальный размер текста 13 px, на вкладках 11.
abstract final class OrdoTypography {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const String family = 'Onest';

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
    color: OrdoColors.graphite,
  );

  // Шкала.

  /// Главная сумма экрана: выручка, итог чека.
  static final TextStyle display = _ui(40, 44, bold, letterSpacing: -1);

  /// Крупный заголовок экрана: «Сегодня», «Товары».
  static final TextStyle largeTitle = _ui(34, 41, bold, letterSpacing: -0.4);

  /// Ответ экрана: «Всё сходится».
  static final TextStyle title1 = _ui(24, 29, bold, letterSpacing: -0.4);

  /// Заголовок шторки и раздела.
  static final TextStyle title2 = _ui(20, 26, bold, letterSpacing: -0.3);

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
    // Моноширинный системный шрифт у каждого телефона свой и слишком
    // широкий для цен: берём Onest с цифрами равной ширины.
    fontFamily: 'Onest',
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w800,
    fontFeatures: [FontFeature.tabularFigures(), FontFeature.slashedZero()],
    color: OrdoColors.torgText,
  );

  // Имена, к которым привыкли экраны. Ведут на ту же шкалу.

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
