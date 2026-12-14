import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Плавная смена размера с учётом «уменьшить движение».
///
/// `AnimatedSize` с нулевой длительностью падает: помечает себя грязным прямо
/// во время раскладки. Поэтому без анимаций его просто нет в дереве.
class OrdoAnimatedSize extends StatelessWidget {
  const new({
    required this.child,
    this.duration = OrdoMotion.base,
    this.alignment = Alignment.center,
    this.onEnd,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  /// Размер доехал. Без анимаций не вызывается.
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) => OrdoMotion.isReduced(context)
      ? child
      : AnimatedSize(
          duration: duration,
          curve: OrdoMotion.curve,
          alignment: alignment,
          onEnd: onEnd,
          child: child,
        );
}
