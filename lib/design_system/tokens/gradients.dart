import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Мягкие переходы сверху вниз: кнопка выглядит объёмной без бликов.
abstract final class OrdoGradients {
  static const accent = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [OrdoColors.accentTop, OrdoColors.accentBottom],
  );

  static const primary = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [OrdoColors.primaryLight, OrdoColors.primary],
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
