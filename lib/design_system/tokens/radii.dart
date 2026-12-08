import 'package:flutter/widgets.dart';

/// Скругления системы F: 10 · 16 · 20 · 28 · капсула и фирменный «рог».
abstract final class OrdoRadii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;

  /// Полностью скруглённые края: чипы, кнопки-капсулы.
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));

  /// «Рог»: три угла круглые, левый нижний острее. Есть только у одного
  /// главного элемента экрана, поэтому глаз сразу находит, куда нажать.
  static BorderRadius horn(double radius) => BorderRadius.only(
    topLeft: Radius.circular(radius),
    topRight: Radius.circular(radius),
    bottomRight: Radius.circular(radius),
    bottomLeft: Radius.circular(radius * 0.36),
  );

  /// «Рог» главной кнопки и плиты: 28 · 28 · 28 · 10.
  static const BorderRadius hornAll = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
    bottomRight: Radius.circular(xl),
    bottomLeft: Radius.circular(sm),
  );

  /// «Рог» героя-плиты на главной: 24 · 24 · 24 · 8.
  static const BorderRadius heroAll = BorderRadius.only(
    topLeft: Radius.circular(24),
    topRight: Radius.circular(24),
    bottomRight: Radius.circular(24),
    bottomLeft: Radius.circular(8),
  );

  /// Шторка: скруглён только верх.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
}
