import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Шрифты и стили текста.
///
/// Manrope — интерфейс, Unbounded — логотип и крупные суммы. Оба вшиты в
/// приложение как вариативные шрифты (`assets/fonts`). Flutter не выбирает
/// насыщенность вариативного шрифта по одному `fontWeight`, поэтому каждый
/// стиль задаёт и `fontWeight`, и ось `wght` через [FontVariation].
abstract final class OrdoTypography {
  static const String uiFamily = 'Manrope';
  static const String displayFamily = 'Unbounded';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Цифры одной ширины: суммы в столбик не «пляшут» при досчёте.
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle _ui(double size, double height, FontWeight weight) =>
      TextStyle(
        fontFamily: uiFamily,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        color: OrdoColors.graphite,
      );

  static TextStyle _display(double size, double height, FontWeight weight) =>
      TextStyle(
        fontFamily: displayFamily,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        fontFeatures: _tabular,
        color: OrdoColors.graphite,
        letterSpacing: -0.5,
      );

  /// Итог чека, сумма на сводке.
  static final TextStyle amountLarge = _display(40, 48, semibold);

  /// Суммы в карточках.
  static final TextStyle amountMedium = _display(28, 34, semibold);

  /// Суммы в строках списков.
  static final TextStyle amountSmall = _display(18, 24, medium);

  /// Знак и название Ordo.
  static final TextStyle logo = _display(24, 28, bold);

  static final TextStyle headline = _ui(24, 30, bold);
  static final TextStyle title = _ui(18, 24, bold);
  static final TextStyle subtitle = _ui(16, 22, semibold);
  static final TextStyle body = _ui(16, 22, regular);
  static final TextStyle bodySmall = _ui(14, 20, regular);
  static final TextStyle label = _ui(15, 20, semibold);
  static final TextStyle caption = _ui(12, 16, medium);
}
