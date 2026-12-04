import 'package:flutter/widgets.dart';

/// Анимации: одна кривая и набор длительностей на всё приложение.
///
/// Одна кривая делает движение узнаваемым: всё «выстреливает» быстро и мягко
/// дотягивается до конца. Это `cubic-bezier(.16, 1, .3, 1)` из макетов.
abstract final class OrdoMotion {
  static const Curve curve = Cubic(0.16, 1, 0.3, 1);

  /// Отклик на нажатие: сжатие кнопки.
  static const Duration press = Duration(milliseconds: 120);

  /// Смена состояния: цвет чипа, ползунок переключателя.
  static const Duration fast = Duration(milliseconds: 200);

  /// Появление и исчезновение элементов.
  static const Duration base = Duration(milliseconds: 320);

  /// Крупные переходы и знак Ordo.
  static const Duration slow = Duration(milliseconds: 600);

  /// Досчёт суммы.
  static const Duration count = Duration(milliseconds: 700);

  /// Насколько сжимается элемент при нажатии.
  static const double pressedScale = 0.96;

  /// Включена ли системная настройка «уменьшить движение».
  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Длительность с учётом «уменьшить движение»: при включённой настройке
  /// анимация не проигрывается, состояние меняется сразу.
  static Duration of(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}
