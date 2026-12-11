import 'package:flutter/widgets.dart';

/// Цвета Ordo, система F: бирюза «Көк» и шафран из варианта E, тёмное
/// «табло» Ordo Торг из варианта A. Любой цвет в интерфейсе берётся отсюда,
/// «магических» значений в виджетах нет.
///
/// Пары «текст на фоне» проверяются тестом на контраст не ниже 4,5:1
/// (`test/design_system/tokens/colors_test.dart`). Добавляя новую пару,
/// добавьте её и в тест.
abstract final class OrdoColors {
  /// Фон экранов: холодный светлый, под бирюзу.
  static const background = Color(0xFFF1F4F3);

  /// Поверхность групп, карточек и полей.
  static const surface = Color(0xFFFFFFFF);

  /// Утопленная поверхность: трек переключателя, кнопка микрофона.
  static const surfaceSunken = Color(0xFFEEF3F1);

  /// Основной текст и почти чёрные элементы.
  static const graphite = Color(0xFF111917);

  /// Поднятая поверхность на тёмном экране: шторка кассы, карточка.
  static const graphiteRaised = Color(0xFF10201E);

  /// Фирменная бирюза «Көк»: главная плита, выбранная вкладка, обычная
  /// тёмная кнопка.
  static const primary = Color(0xFF0B4A45);

  /// Бирюза при нажатии.
  static const primaryPressed = Color(0xFF083A36);

  /// Светлая бирюза: тональная кнопка, выбранная вкладка, аватар.
  static const primaryContainer = Color(0xFFE3EDEB);

  /// Вторичный текст на бирюзовой плите.
  static const onPrimaryMuted = Color(0xFFCFE3E0);

  /// Шафран: одно главное действие на экране. Только фон под тёмным текстом,
  /// никогда не цвет текста на белом (контраст около 1,8:1).
  static const accent = Color(0xFFF6B40E);

  /// Шафран при нажатии.
  static const accentPressed = Color(0xFFDDA109);

  /// Второстепенный текст: подписи, подсказки.
  static const muted = Color(0xFF5E6B69);

  /// Второстепенный текст на тёмном экране.
  static const mutedOnDark = Color(0xFF9DB0AD);

  /// Текст на тёмном и на бирюзе.
  static const onGraphite = Color(0xFFFFFFFF);

  /// Тонкие границы и разделители. Не для текста.
  static const border = Color(0xFFD5DDDB);

  /// Успех: продажа проведена, касса сходится.
  static const success = Color(0xFF1E7A4C);
  static const successContainer = Color(0xFFE2F2E8);

  /// Предупреждение: срок сегодня, остаток заканчивается.
  static const warning = Color(0xFF8A5A00);
  static const warningContainer = Color(0xFFFFF3D6);

  /// Ошибка и опасные действия: тревога, списание.
  static const danger = Color(0xFFB3261E);
  static const dangerContainer = Color(0xFFFBE9E7);

  /// Офлайн: не ошибка, а «сохранено на телефоне». Серый, не красный.
  static const offline = Color(0xFF56605E);
  static const offlineContainer = Color(0xFFE3E8E7);

  /// Информация и ссылки: та же бирюза.
  static const Color info = primary;

  /// Ночной фон: камера кассы, экран «Продано».
  static const night = Color(0xFF050F0E);

  /// Шафран на тёмном экране для рамки сканера и текста — читается.
  static const dangerOnDark = Color(0xFFFF8A7E);

  /// Прозрачный: фон второстепенной кнопки.
  static const transparent = Color(0x00000000);

  /// Полупрозрачная белая подложка на камере: кнопки и переключатели
  /// поверх видео.
  static const glassOnDark = Color(0x24FFFFFF);

  /// Затемнение под шторками.
  static const scrim = Color(0x73050F0E);

  // Ordo Торг: тёмное «табло», скруглённое как остальная система.

  static const torgBackground = Color(0xFF0C1411);
  static const torgSurface = Color(0xFF141E1A);
  static const torgSurfaceRaised = Color(0xFF1B2722);
  static const torgBorder = Color(0xFF24332D);
  static const torgText = Color(0xFFE6ECE8);
  static const torgDim = Color(0xFF8FA39A);

  /// Сигнальный янтарь табло: таймер, лучшая цена, главная кнопка.
  static const torgSignal = Color(0xFFFFB000);
  static const torgSuccess = Color(0xFF4ADE80);
  static const torgDanger = Color(0xFFFF6B5E);
}
