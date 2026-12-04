/// Отступы. Шаг 4 px: так элементы выравниваются по одной сетке.
abstract final class OrdoSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Отступ контента от краёв экрана.
  static const double screen = lg;
}

/// Размеры элементов управления.
abstract final class OrdoSizes {
  /// Минимальная зона нажатия. В правилах проекта не меньше 44 px; берём 48,
  /// как в Material, чтобы продавец попадал пальцем на ходу.
  static const double minTouchTarget = 48;

  /// Высота основных кнопок и полей ввода.
  static const double control = 52;

  /// Высота сегментированного переключателя и чипов.
  static const double compactControl = 40;

  /// Толщина рамок.
  static const double borderWidth = 1;

  /// Толщина рамки поля в фокусе.
  static const double focusBorderWidth = 2;

  /// Размер иконок внутри кнопок.
  static const double icon = 20;
}
