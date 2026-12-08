import 'package:flutter/widgets.dart';

/// Анимации: одна кривая и набор длительностей на всё приложение.
///
/// Одна кривая делает движение узнаваемым: всё «выстреливает» быстро и мягко
/// дотягивается до конца. Это `cubic-bezier(.2, 0, 0, 1)` из системы F.
abstract final class OrdoMotion {
  static const Curve curve = Cubic(0.2, 0, 0, 1);

  /// Отклик на нажатие: сжатие кнопки.
  static const Duration press = Duration(milliseconds: 150);

  /// Смена состояния: цвет чипа, ползунок переключателя.
  static const Duration fast = Duration(milliseconds: 200);

  /// Появление и исчезновение элементов.
  static const Duration base = Duration(milliseconds: 300);

  /// Крупные переходы и знак Ordo.
  static const Duration slow = Duration(milliseconds: 600);

  /// Шторка и переход между экранами.
  static const Duration sheet = Duration(milliseconds: 450);

  /// Досчёт суммы.
  static const Duration count = Duration(milliseconds: 700);

  /// Насколько сжимается элемент при нажатии.
  static const double pressedScale = 0.97;

  /// Включена ли системная настройка «уменьшить движение».
  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Длительность с учётом «уменьшить движение»: при включённой настройке
  /// анимация не проигрывается, состояние меняется сразу.
  static Duration of(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}
