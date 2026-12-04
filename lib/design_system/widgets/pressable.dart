import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// «Пружинка»: элемент слегка сжимается под пальцем и мягко возвращается.
///
/// Общая для кнопок, карточек и чипов, чтобы отклик был одинаковым по всему
/// приложению. Нажатие срабатывает сразу по отпусканию пальца: анимация
/// не задерживает действие, касса не ждёт её окончания.
class Pressable extends StatefulWidget {
  const new({
    required this.child,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  final Widget child;

  /// `null` — элемент неактивен: не сжимается и не реагирует.
  final VoidCallback? onPressed;

  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  var _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed && _enabled ? OrdoMotion.pressedScale : 1.0;
    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: scale,
          duration: OrdoMotion.of(context, OrdoMotion.press),
          curve: OrdoMotion.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
