import 'package:flutter/widgets.dart';

/// Тени. Бирюзовый оттенок вместо чёрного: на светлом фоне так чище.
abstract final class OrdoShadows {
  /// Карточка на фоне экрана. Группы в системе F плоские, тень — редкость.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A0B4A45), blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// Плавающая панель: вкладки, поиск, главная кнопка. 0 8 24 / 12%.
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1F0B4A45), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Свечение под шафрановой кнопкой: 0 8 20 / 28%.
  static const List<BoxShadow> accent = [
    BoxShadow(color: Color(0x47F2A900), blurRadius: 20, offset: Offset(0, 8)),
  ];

  /// Под тёмной кнопкой: тихое, чтобы шафран оставался главным.
  static const List<BoxShadow> primary = [
    BoxShadow(color: Color(0x330B4A45), blurRadius: 14, offset: Offset(0, 5)),
  ];

  /// Ползунок сегментированного переключателя.
  static const List<BoxShadow> thumb = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1)),
  ];

  /// Тост поверх всего.
  static const List<BoxShadow> toast = [
    BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 10)),
  ];
}
