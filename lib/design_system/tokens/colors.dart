import 'package:flutter/widgets.dart';

/// Пара цветов пузыря и цвет подписи на нём.
enum OrdoBubbleTone {
  teal(Color(0xFF16665E), Color(0xFF0B4A45), Color(0xFFFFFFFF)),
  saffron(Color(0xFFFFD35C), Color(0xFFF2A900), Color(0xFF1F1700)),
  mint(Color(0xFFB9F0D6), Color(0xFF7FD3AE), Color(0xFF0C2B22)),
  coral(Color(0xFFFFB59E), Color(0xFFF58A6B), Color(0xFF35110A)),
  sky(Color(0xFFBFD9F2), Color(0xFF8DB6DE), Color(0xFF0E2438)),
  sand(Color(0xFFE6DFCF), Color(0xFFC9BEA5), Color(0xFF2C2617));

  new(this.light, this.base, this.text);

  final Color light;
  final Color base;
  final Color text;
}

/// Цвета Ordo: тёплый светлый фон, бирюза «Көк», шафран, тёмное «табло»
/// Ordo Торг и ночной экран помощника. Любой цвет в интерфейсе берётся отсюда,
/// «магических» значений в виджетах нет.
///
/// Пары «текст на фоне» проверяются тестом на контраст не ниже 4,5:1
/// (`test/design_system/tokens/colors_test.dart`). Добавляя новую пару,
/// добавьте её и в тест.
abstract final class OrdoColors {
  /// Фон экранов: тёплый светлый, белые карточки на нём читаются без теней.
  static const background = Color(0xFFF4F3EF);

  /// Поверхность групп, карточек и полей.
  static const surface = Color(0xFFFFFFFF);

  /// Утопленная поверхность: трек переключателя, кнопка микрофона.
  static const surfaceSunken = Color(0xFFECEAE4);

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
  static const primaryContainer = Color(0xFFE1EEEA);

  /// Приглушённая бирюза: вторая точка на полосе остатков. Не для текста.
  static const primarySoft = Color(0xFF9FC9BF);

  /// Верх бирюзового перехода на кнопках и плитах.
  static const primaryLight = Color(0xFF16665E);

  /// Вторичный текст на бирюзовой плите.
  static const onPrimaryMuted = Color(0xFFCFE3E0);

  /// Шафран: одно главное действие на экране. Только фон под тёмным текстом,
  /// никогда не цвет текста на белом (контраст около 1,8:1).
  static const accent = Color(0xFFF6B40E);

  /// Края шафранового перехода главной кнопки.
  static const accentTop = Color(0xFFFFC93C);
  static const accentBottom = Color(0xFFF2A900);

  /// Шафран при нажатии.
  static const accentPressed = Color(0xFFDDA109);

  /// Второстепенный текст: подписи, подсказки.
  static const muted = Color(0xFF5C6461);

  /// Второстепенный текст на тёмном экране.
  /// Пояснение на тёмных карточках выбора.
  static const onWorld = Color(0xFFD5DEDB);

  static const mutedOnDark = Color(0xFF9DB0AD);

  /// Текст на тёмном и на бирюзе.
  static const onGraphite = Color(0xFFFFFFFF);

  /// Тонкие границы и разделители. Не для текста.
  static const border = Color(0xFFDEDCD4);

  /// Стрелка «дальше» в строке.
  static const chevron = Color(0xFFB8B7B0);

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
  /// Цвета аватаров. На каждом белый текст читается (контраст от 4.5:1).
  static const avatars = [
    Color(0xFF0B6E63),
    Color(0xFFA85509),
    Color(0xFF5B4BB7),
    Color(0xFF1F6FB2),
    Color(0xFFB23A48),
    Color(0xFF9C2F7A),
    Color(0xFF2F7A3D),
  ];

  /// Счета в «Деньгах»: наличные, МБанк, О!Деньги, карта.
  static const accountCash = Color(0xFF2F7A3D);
  static const accountMbank = Color(0xFF0B8A70);
  static const accountOdengi = Color(0xFFC2267B);
  static const accountCard = Color(0xFF2A62B8);

  /// Цвета знака MBank из его официального файла.
  static const mbankGreen = [Color(0xFF007E8B), Color(0xFF009C4D)];
  static const mbankYellow = Color(0xFFFABF00);

  /// Фирменные цвета мессенджеров: кнопку узнают раньше, чем прочитают.
  static const whatsapp = Color(0xFF25D366);

  /// Чужие знаки на кнопках входа: цвета задают их владельцы.
  static const brandTelegram = Color(0xFF26A5E4);
  static const brandGoogleRed = Color(0xFFEA4335);
  static const brandGoogleBlue = Color(0xFF4285F4);
  static const brandGoogleYellow = Color(0xFFFBBC05);
  static const brandGoogleGreen = Color(0xFF34A853);
  static const telegram = Color(0xFF229ED9);

  /// Отметки на сообщениях: каждую узнают по цвету.
  static const reactionHeart = Color(0xFFE5486B);
  static const reactionLike = Color(0xFF3B82E0);
  static const reactionDone = Color(0xFF1F9D63);
  static const reactionFire = Color(0xFFEE7A1C);
  static const reactionSmile = Color(0xFFD9960B);
  static const reactionQuestion = Color(0xFF8465E0);

  /// Фон, на котором показывают товар.
  static const stage = Color(0xFFD3DAD7);

  /// Плитки «Прикрепить»: у каждого действия свой цвет, чтобы находить его
  /// взглядом, а не читать подписи.
  static const tileBlue = Color(0xFFE5F0FF);
  static const onTileBlue = Color(0xFF2A62B8);
  static const tileViolet = Color(0xFFEFEAFB);
  static const onTileViolet = Color(0xFF5B4FD1);

  /// Пустая отметка поверх фото: видна и на светлом, и на тёмном снимке.
  static const photoCheck = Color(0x2E000000);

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

  /// Товар в центре арены: тёмная бронза и светлый контур.
  static const torgCore = Color(0xFF3A3214);
  static const torgCoreDeep = Color(0xFF14110A);
  static const torgCoreLine = Color(0xFFFFD36A);

  /// Шампань: тихое золото мелких подписей на тёмном.
  static const torgChampagne = Color(0xFFF3DCA2);

  /// Кружки магазинов на арене: на каждом читается тёмная подпись.
  static const torgShops = [
    Color(0xFF9FE8C4),
    Color(0xFFC9D8FF),
    Color(0xFFFFD9C2),
    Color(0xFFE3D3FF),
    Color(0xFFD9E3DF),
  ];

  // Помощник: ночной экран с живой сферой.

  static const assistantTop = Color(0xFF15302B);
  static const assistantBase = Color(0xFF0A1311);
  static const assistantSurface = Color(0xFF1B2925);
  static const assistantMuted = Color(0xFFB4C4BF);
  static const assistantMint = Color(0xFF9FE8C4);
  static const assistantDeep = Color(0xFF16867A);
  static const assistantLine = Color(0x1AFFFFFF);

  // «Турбо»: бордовая ночь и розовое золото.

  static const turboTop = Color(0xFF5C1226);
  static const turboBase = Color(0xFF17060B);
  static const turboSurface = Color(0xFF3A101B);
  static const turboMuted = Color(0xFFE3C2C6);
  static const turboGlow = Color(0xFFFFC2A6);
  static const turboDeep = Color(0xFFC02A48);
}
