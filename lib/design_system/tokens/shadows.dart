import 'package:flutter/widgets.dart';

/// Тени. Мягкие и тёплые: на светлом фоне резкая чёрная тень выглядит грязно.
abstract final class OrdoShadows {
  /// Карточка на фоне экрана.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F0D0F14), blurRadius: 12, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x0A0D0F14), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// Поднятый элемент: нижняя панель, всплывающее окно.
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1F0D0F14), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Ползунок сегментированного переключателя.
  static const List<BoxShadow> thumb = [
    BoxShadow(color: Color(0x140D0F14), blurRadius: 6, offset: Offset(0, 2)),
  ];
}
