import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Шрифт и стили текста.
///
/// Onest: мягкая современная кириллица, хорошо читается мелко на дешёвых
/// экранах. Вшит в приложение, поэтому одинаков на всех телефонах и не
/// требует интернета. Шкала спокойная: крупно только суммы, подписи 13 px,
/// на вкладках 12 (ADR 0015).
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
  static final TextStyle display = _ui(36, 42, bold, letterSpacing: -1);

  /// Крупный заголовок экрана: «Сегодня», «Товары».
  static final TextStyle largeTitle = _ui(28, 34, bold, letterSpacing: -0.6);

  /// Ответ экрана: «Всё сходится».
  static final TextStyle title1 = _ui(22, 28, bold, letterSpacing: -0.3);

  /// Заголовок шторки и раздела.
  static final TextStyle title2 = _ui(19, 25, semibold, letterSpacing: -0.2);

  /// Главная строка в группе, сумма в строке.
  static final TextStyle head = _ui(16, 22, semibold);

  /// Основной текст.
  static final TextStyle body = _ui(16, 22, regular);

  /// Строка списка.
  static final TextStyle callout = _ui(15, 21, regular);

  /// Подписи и кнопки поменьше.
  static final TextStyle subhead = _ui(14, 20, regular);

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

  /// Текст переписки: строки свободнее, чем в списках, — чат читают долго.
  /// Размер человек меняет сам.
  static final TextStyle chatText = _ui(16, 22.4, regular);

  /// Время в пузыре: мельче подписей, чтобы не спорить с текстом.
  static final TextStyle chatTime = _ui(12, 16, medium);

  // Имена, к которым привыкли экраны. Ведут на ту же шкалу.

  /// Итог чека, сумма на главной.
  static final TextStyle amountLarge = display;

  /// Суммы в шторках и карточках.
  static final TextStyle amountMedium = _ui(28, 34, bold, letterSpacing: -0.6);

  /// Суммы в строках списков.
  static final TextStyle amountSmall = head;

  /// Слово «ordo» рядом со знаком.
  static final TextStyle logo = _ui(22, 26, bold, letterSpacing: -0.8);

  static final TextStyle headline = title1;
  static final TextStyle title = title2;
  static final TextStyle subtitle = head;
  static final TextStyle bodySmall = subhead;
  static final TextStyle label = _ui(15, 20, semibold);
  static final TextStyle caption = _ui(13, 18, medium);
}
