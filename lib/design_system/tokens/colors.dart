import 'package:flutter/widgets.dart';

/// Цвета Ordo. Любой цвет в интерфейсе берётся отсюда, «магических» значений
/// в виджетах нет.
///
/// Пары «текст на фоне» проверяются тестом на контраст не ниже 4,5:1
/// (`test/design_system/tokens/colors_test.dart`). Добавляя новую пару,
/// добавьте её и в тест.
abstract final class OrdoColors {
  /// Тёплый светлый фон экранов.
  static const background = Color(0xFFF4F3EF);

  /// Поверхность карточек и полей: чуть светлее фона.
  static const surface = Color(0xFFFFFFFF);

  /// Утопленная поверхность: трек переключателя, неактивный чип.
  static const surfaceSunken = Color(0xFFE9E7E1);

  /// Основной текст и тёмные элементы.
  static const graphite = Color(0xFF0D0F14);

  /// Поднятая тёмная поверхность внутри тёмной карточки.
  static const graphiteRaised = Color(0xFF1C1F27);

  /// Акцент. Только фон или заливка под графитовым текстом: лимонный текст
  /// на светлом фоне не читается (контраст около 1,2:1).
  static const lime = Color(0xFFC8F25C);

  /// Второстепенный текст: подписи, подсказки.
  static const muted = Color(0xFF5F6470);

  /// Второстепенный текст на тёмной карточке.
  static const mutedOnDark = Color(0xFFA3A8B4);

  /// Текст на графите.
  static const onGraphite = Color(0xFFF4F3EF);

  /// Тонкие границы и разделители. Не для текста.
  static const border = Color(0xFFDAD8D1);

  /// Успех: продажа проведена, скан принят.
  static const success = Color(0xFF2E7D32);

  /// Предупреждение: остаток заканчивается, долг скоро просрочен.
  static const warning = Color(0xFFA15C00);

  /// Ошибка и опасные действия: неверный IMEI, отмена чека.
  static const danger = Color(0xFFC0352A);

  /// Информация и ссылки.
  static const info = Color(0xFF2453B3);

  /// Прозрачный: фон второстепенной кнопки.
  static const transparent = Color(0x00000000);

  /// Затемнение под модальными окнами.
  static const scrim = Color(0x660D0F14);
}
