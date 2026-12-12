import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Переход между экранами: новый выезжает справа, прежний уходит на
/// четверть и чуть темнеет. Одна кривая с остальными движениями.
class OrdoPageTransitionsBuilder extends PageTransitionsBuilder {
  const new();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => OrdoMotion.base;

  static final Animatable<Offset> _enter = Tween<Offset>(
    begin: const Offset(1, 0),
    end: Offset.zero,
  ).chain(CurveTween(curve: OrdoMotion.curve));

  static final Animatable<Offset> _leave = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(-0.25, 0),
  ).chain(CurveTween(curve: OrdoMotion.curve));

  static final Animatable<Color?> _dim = ColorTween(
    begin: OrdoColors.transparent,
    end: OrdoColors.night.withValues(alpha: 0.12),
  ).chain(CurveTween(curve: OrdoMotion.curve));

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (OrdoMotion.isReduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return SlideTransition(
      position: _leave.animate(secondaryAnimation),
      child: SlideTransition(
        position: route.fullscreenDialog
            ? Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).chain(CurveTween(curve: OrdoMotion.curve)).animate(animation)
            : _enter.animate(animation),
        child: AnimatedBuilder(
          animation: secondaryAnimation,
          builder: (context, child) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(color: _dim.evaluate(secondaryAnimation)),
            child: child,
          ),
          child: child,
        ),
      ),
    );
  }
}
