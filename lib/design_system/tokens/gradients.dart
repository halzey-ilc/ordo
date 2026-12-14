import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Мягкие переходы сверху вниз: кнопка выглядит объёмной без бликов.
abstract final class OrdoGradients {
  static const accent = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [OrdoColors.accentTop, OrdoColors.accentBottom],
  );

  /// Блик по верхней кромке выпуклой кнопки.
  static const buttonEdge = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0, 0.5],
    colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
  );

  static const primary = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [OrdoColors.primaryLight, OrdoColors.primary],
  );

  /// Мир покупателя: ночной город с тёплым углом.
  static const marketWorld = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B2422), Color(0xFF22302C), Color(0xFF4A3A10)],
    stops: [0, 0.55, 1],
  );

  /// Приветствие: витрина в свете прожектора.
  static const welcome = RadialGradient(
    center: Alignment(0, -0.3),
    radius: 1.05,
    colors: [Color(0xFF1C776D), OrdoColors.primary, Color(0xFF04211E)],
    stops: [0, 0.48, 1],
  );

  /// Луч прожектора над стендом.
  static const welcomeBeam = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x33FFFFFF), Color(0x0DFFFFFF), Color(0x00FFFFFF)],
    stops: [0, 0.7, 1],
  );

  /// Верх ступени стенда: светлее там, куда падает луч.
  static const welcomeStep = RadialGradient(
    radius: 0.9,
    colors: [Color(0xFF2A8D81), Color(0xFF0D4F49)],
  );

  /// Боковина ступени.
  static const welcomeStepSide = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0C4842), Color(0xFF062F2B)],
  );

  /// Мир магазина: бирюза «Көк».
  static const shopWorld = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F5A54), OrdoColors.primary, Color(0xFF07332F)],
  );

  /// Ночной экран помощника: свет идёт от сферы.
  static const assistant = RadialGradient(
    center: Alignment(0, -0.52),
    radius: 1.1,
    colors: [OrdoColors.assistantTop, OrdoColors.assistantBase],
  );

  /// Торг: тёмная плитка с янтарным отсветом из угла.
  static const torg = RadialGradient(
    center: Alignment.topRight,
    radius: 1.3,
    colors: [Color(0xFF3A2C08), OrdoColors.torgBackground],
  );

  /// Фон табло Торга: отсвет арены сверху, к низу почти чёрный.
  static const torgBoard = RadialGradient(
    center: Alignment(0, -0.44),
    radius: 1.2,
    colors: [Color(0xFF2A2208), OrdoColors.torgBackground, Color(0xFF060B09)],
    stops: [0, 0.55, 1],
  );

  /// Уведомление Торга: ночное стекло с тёплым отсветом снизу.
  static const torgNotice = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C2925), OrdoColors.torgBackground, Color(0xFF1A160B)],
    stops: [0, 0.55, 1],
  );

  /// Тонкая кромка уведомления: шампань гаснет к середине.
  static const torgNoticeEdge = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xB3F3DCA2), Color(0x1FF3DCA2), Color(0x66F3DCA2)],
    stops: [0, 0.5, 1],
  );

  /// Подложка под телефоном: тёмная бронза.
  static const torgTile = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [OrdoColors.torgCore, OrdoColors.torgCoreDeep],
  );

  /// Затемнение краёв кадра камеры.
  static const camera = RadialGradient(
    center: Alignment(0, -0.2),
    radius: 1.1,
    colors: [Color(0x00050F0E), Color(0x59050F0E), Color(0xB3050F0E)],
    stops: [0.35, 0.65, 1],
  );

  /// Кнопки поверх камеры стоят на плавной тени, а не на полосе.
  static const cameraControls = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00050F0E), Color(0xCC050F0E)],
  );

  /// Аватар: сверху чуть светлее, круг выглядит объёмным.
  static LinearGradient avatar(Color color) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.lerp(color, OrdoColors.surface, 0.18)!, color],
  );

  /// Светлый шафран: второстепенная плитка рядом с главной кнопкой.
  static const accentSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE7A6), OrdoColors.accentTop],
  );

  /// Плитка «Камера» в сетке фото.
  static const cameraTile = RadialGradient(
    center: Alignment(0, -0.2),
    radius: 0.9,
    colors: [Color(0xFF3B4542), Color(0xFF151A19)],
  );
}
