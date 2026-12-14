import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';

/// Цвета помощника: мятный ночной в обычном режиме, бордовый в «Турбо».
@immutable
final class AssistantColors {
  const new({
    required this.top,
    required this.base,
    required this.surface,
    required this.muted,
    required this.glow,
    required this.deep,
  });

  /// Перелив между режимами, пока экран меняет цвет.
  new lerp(AssistantColors a, AssistantColors b, double t)
    : top = Color.lerp(a.top, b.top, t)!,
      base = Color.lerp(a.base, b.base, t)!,
      surface = Color.lerp(a.surface, b.surface, t)!,
      muted = Color.lerp(a.muted, b.muted, t)!,
      glow = Color.lerp(a.glow, b.glow, t)!,
      deep = Color.lerp(a.deep, b.deep, t)!;

  static const normal = AssistantColors(
    top: OrdoColors.assistantTop,
    base: OrdoColors.assistantBase,
    surface: OrdoColors.assistantSurface,
    muted: OrdoColors.assistantMuted,
    glow: OrdoColors.assistantMint,
    deep: OrdoColors.assistantDeep,
  );
  static const turbo = AssistantColors(
    top: OrdoColors.turboTop,
    base: OrdoColors.turboBase,
    surface: OrdoColors.turboSurface,
    muted: OrdoColors.turboMuted,
    glow: OrdoColors.turboGlow,
    deep: OrdoColors.turboDeep,
  );

  final Color top;
  final Color base;
  final Color surface;
  final Color muted;

  /// Светлый цвет сферы, ссылок и галочек.
  final Color glow;

  /// Глубокий цвет свечения.
  final Color deep;

  Gradient get background => RadialGradient(
    center: const Alignment(0, -0.52),
    radius: 1.1,
    colors: [top, base],
  );
}

/// Раздаёт цвета режима вниз; смена режима переливается, а не мигает.
class AssistantSkin extends StatelessWidget {
  const new({required this.turbo, required this.child, super.key});

  final bool turbo;
  final Widget child;

  static AssistantColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Skin>()?.colors ??
      AssistantColors.normal;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: turbo ? 1 : 0),
    duration: OrdoMotion.of(context, OrdoMotion.slow),
    curve: OrdoMotion.curve,
    builder: (context, t, child) => _Skin(
      colors: AssistantColors.lerp(
        AssistantColors.normal,
        AssistantColors.turbo,
        t,
      ),
      child: child!,
    ),
    child: child,
  );
}

class _Skin extends InheritedWidget {
  const new({required this.colors, required super.child});

  final AssistantColors colors;

  @override
  bool updateShouldNotify(_Skin old) =>
      old.colors.glow != colors.glow || old.colors.base != colors.base;
}
