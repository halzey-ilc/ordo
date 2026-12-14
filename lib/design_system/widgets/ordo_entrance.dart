import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Мягкое появление: содержимое всплывает снизу и проявляется. [order]
/// задаёт очередь, чтобы части экрана появлялись одна за другой.
///
/// Играет один раз при первом показе, дальше ничего не стоит.
class OrdoEntrance extends StatefulWidget {
  const new({required this.child, this.order = 0, super.key});

  final Widget child;

  /// Которым по счёту появляется, с нуля.
  final int order;

  static const _step = 70;
  static const _length = 420;
  static const _rise = 22.0;

  @override
  State<OrdoEntrance> createState() => _OrdoEntranceState();
}

class _OrdoEntranceState extends State<OrdoEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _value;

  @override
  void initState() {
    super.initState();
    final delay = widget.order * OrdoEntrance._step;
    final total = delay + OrdoEntrance._length;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _value = CurvedAnimation(
      parent: _controller,
      curve: Interval(delay / total, 1, curve: OrdoMotion.curve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OrdoMotion.isReduced(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _value,
    child: AnimatedBuilder(
      animation: _value,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, (1 - _value.value) * OrdoEntrance._rise),
        child: child,
      ),
      child: widget.child,
    ),
  );
}
