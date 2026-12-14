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
  test('подпись на каждом пузыре читается', () {
    for (final tone in OrdoBubbleTone.values) {
      expect(_contrast(tone.text, tone.base), greaterThanOrEqualTo(4.5));
      expect(_contrast(tone.text, tone.light), greaterThanOrEqualTo(4.5));
    }
  });

  // Все пары «текст на фоне», которые используются в интерфейсе.
  // Новая пара в виджетах = новая строка здесь.
  const textPairs = <(String, Color, Color)>[
    ('graphite / background', OrdoColors.graphite, OrdoColors.background),
    ('graphite / surface', OrdoColors.graphite, OrdoColors.surface),
    ('graphite / sunken', OrdoColors.graphite, OrdoColors.surfaceSunken),
    ('graphite / accent', OrdoColors.graphite, OrdoColors.accent),
    ('muted / background', OrdoColors.muted, OrdoColors.background),
    ('muted / surface', OrdoColors.muted, OrdoColors.surface),
    ('muted / sunken', OrdoColors.muted, OrdoColors.surfaceSunken),
    ('onGraphite / graphite', OrdoColors.onGraphite, OrdoColors.graphite),
    ('onGraphite / primary', OrdoColors.onGraphite, OrdoColors.primary),
    ('graphite / accentTop', OrdoColors.graphite, OrdoColors.accentTop),
    ('graphite / accentBottom', OrdoColors.graphite, OrdoColors.accentBottom),
    (
      'onGraphite / primaryLight',
      OrdoColors.onGraphite,
      OrdoColors.primaryLight,
    ),
    (
      'assistantMuted / assistantTop',
      OrdoColors.assistantMuted,
      OrdoColors.assistantTop,
    ),
    (
      'assistantMuted / assistantSurface',
      OrdoColors.assistantMuted,
      OrdoColors.assistantSurface,
    ),
    ('turboMuted / turboTop', OrdoColors.turboMuted, OrdoColors.turboTop),
    (
      'turboMuted / turboSurface',
      OrdoColors.turboMuted,
      OrdoColors.turboSurface,
    ),
    ('turboGlow / turboTop', OrdoColors.turboGlow, OrdoColors.turboTop),
    (
      'assistantMint / assistantTop',
      OrdoColors.assistantMint,
      OrdoColors.assistantTop,
    ),
    (
      'accentTop / assistantBase',
      OrdoColors.accentTop,
      OrdoColors.assistantBase,
    ),
    ('onPrimaryMuted / primary', OrdoColors.onPrimaryMuted, OrdoColors.primary),
    (
      'primary / primaryContainer',
      OrdoColors.primary,
      OrdoColors.primaryContainer,
    ),
    ('primary / surface', OrdoColors.primary, OrdoColors.surface),
    ('primary / background', OrdoColors.primary, OrdoColors.background),
    ('mutedOnDark / night', OrdoColors.mutedOnDark, OrdoColors.night),
    ('mutedOnDark / raised', OrdoColors.mutedOnDark, OrdoColors.graphiteRaised),
    ('onGraphite / night', OrdoColors.onGraphite, OrdoColors.night),
    ('accent / night', OrdoColors.accent, OrdoColors.night),
    ('dangerOnDark / night', OrdoColors.dangerOnDark, OrdoColors.night),
    ('success / background', OrdoColors.success, OrdoColors.background),
    ('success / surface', OrdoColors.success, OrdoColors.surface),
    ('success / container', OrdoColors.success, OrdoColors.successContainer),
    ('warning / background', OrdoColors.warning, OrdoColors.background),
    ('warning / surface', OrdoColors.warning, OrdoColors.surface),
    ('warning / container', OrdoColors.warning, OrdoColors.warningContainer),
    ('danger / background', OrdoColors.danger, OrdoColors.background),
    ('danger / surface', OrdoColors.danger, OrdoColors.surface),
    ('danger / container', OrdoColors.danger, OrdoColors.dangerContainer),
    ('offline / container', OrdoColors.offline, OrdoColors.offlineContainer),
    ('surface / danger', OrdoColors.surface, OrdoColors.danger),
    (
      'torgText / torgBackground',
      OrdoColors.torgText,
      OrdoColors.torgBackground,
    ),
    ('torgDim / torgSurface', OrdoColors.torgDim, OrdoColors.torgSurface),
    ('torgSignal / torgSurface', OrdoColors.torgSignal, OrdoColors.torgSurface),
    (
      'torgBackground / torgSignal',
      OrdoColors.torgBackground,
      OrdoColors.torgSignal,
    ),
  ];

  for (final (name, text, background) in textPairs) {
    test('контраст $name не ниже 4,5:1', () {
      expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
    });
  }

  test('шафран не годится для текста на светлом фоне', () {
    // Если кто-то осветлит фон или затемнит шафран, тест напомнит
    // пересмотреть правило в комментарии OrdoColors.accent.
    expect(_contrast(OrdoColors.accent, OrdoColors.background), lessThan(3));
  });

  test('шафрановый знак на бирюзе различим (графика, не ниже 3:1)', () {
    expect(_contrast(OrdoColors.accent, OrdoColors.primary), greaterThan(3));
  });
}
