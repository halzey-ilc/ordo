/// Отступы. Шаг 4 px: 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40.
abstract final class OrdoSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xlg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Отступ контента от краёв экрана.
  static const double screen = lg;

  /// Место под плавающей панелью вкладок: 64 панель + 28 снизу + запас.
  static const double tabBarClearance = 112;
}

/// Размеры элементов управления.
abstract final class OrdoSizes {
  /// Минимальная зона нажатия.
  static const double minTouchTarget = 48;

  /// Высота главных кнопок и полей ввода.
  static const double control = 56;

  /// Малая кнопка в строке: «Напомнить», «Позвонить».
  static const double controlSmall = 44;

  /// Высота сегментированного переключателя и чипов.
  static const double compactControl = 40;

  /// Строка группы.
  static const double row = 56;

  /// Плавающая панель вкладок и главная кнопка рядом с ней.
  static const double tabBar = 64;

  /// Толщина рамок.
  static const double borderWidth = 1.5;

  /// Толщина рамки поля в фокусе.
  static const double focusBorderWidth = 2;

  /// Размер иконок внутри кнопок.
  static const double icon = 22;
}
