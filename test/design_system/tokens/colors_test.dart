import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Контраст по WCAG 2.x: (L1 + 0,05) / (L2 + 0,05).
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // Все пары «текст на фоне», которые используются в интерфейсе.
  // Новая пара в виджетах = новая строка здесь.
  const textPairs = <(String, Color, Color)>[
    ('graphite / background', OrdoColors.graphite, OrdoColors.background),
    ('graphite / surface', OrdoColors.graphite, OrdoColors.surface),
    ('graphite / sunken', OrdoColors.graphite, OrdoColors.surfaceSunken),
    ('graphite / lime', OrdoColors.graphite, OrdoColors.lime),
    ('muted / background', OrdoColors.muted, OrdoColors.background),
    ('muted / surface', OrdoColors.muted, OrdoColors.surface),
    ('muted / sunken', OrdoColors.muted, OrdoColors.surfaceSunken),
    ('onGraphite / graphite', OrdoColors.onGraphite, OrdoColors.graphite),
    ('mutedOnDark / graphite', OrdoColors.mutedOnDark, OrdoColors.graphite),
    ('success / background', OrdoColors.success, OrdoColors.background),
    ('success / surface', OrdoColors.success, OrdoColors.surface),
    ('warning / background', OrdoColors.warning, OrdoColors.background),
    ('warning / surface', OrdoColors.warning, OrdoColors.surface),
    ('danger / background', OrdoColors.danger, OrdoColors.background),
    ('danger / surface', OrdoColors.danger, OrdoColors.surface),
    ('info / background', OrdoColors.info, OrdoColors.background),
    ('info / surface', OrdoColors.info, OrdoColors.surface),
    ('surface / danger', OrdoColors.surface, OrdoColors.danger),
  ];

  for (final (name, text, background) in textPairs) {
    test('контраст $name не ниже 4,5:1', () {
      expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
    });
  }

  test('лимонный не годится для текста на светлом фоне', () {
    // Защита от соблазна: если кто-то осветлит фон или затемнит лимон,
    // тест напомнит пересмотреть правило в комментарии OrdoColors.lime.
    expect(_contrast(OrdoColors.lime, OrdoColors.background), lessThan(3));
  });

  test('знак на тёмном фоне различим (графика, не ниже 3:1)', () {
    expect(_contrast(OrdoColors.lime, OrdoColors.graphite), greaterThan(3));
  });
}
