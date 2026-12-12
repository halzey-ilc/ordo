import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/bubble_simulation.dart';

/// Доля, показанная пузырём.
@immutable
class OrdoBubble {
  const new({required this.label, required this.share});

  final String label;

  /// От 0 до 1; площадь пузыря пропорциональна ей.
  final double share;
}

/// Живые пузыри: размер — доля. Их можно толкать, бросать и сжимать,
/// касание выбирает.
///
/// Рисуются одним `CustomPainter`: дерево виджетов на кадрах не
/// перестраивается. С «уменьшить движение» пузыри стоят на местах.
class OrdoBubbles extends StatefulWidget {
  const new({
    required this.bubbles,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<OrdoBubble> bubbles;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<OrdoBubbles> createState() => _OrdoBubblesState();
}

class _OrdoBubblesState extends State<OrdoBubbles>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final _frame = ValueNotifier<int>(0);
  BubbleSimulation? _simulation;
  Duration _last = Duration.zero;
  double _debt = 0;

  List<double> get _shares => [for (final b in widget.bubbles) b.share];

  @override
  void didUpdateWidget(OrdoBubbles old) {
    super.didUpdateWidget(old);
    final simulation = _simulation;
    if (simulation == null) return;
    if (simulation.bodies.length != widget.bubbles.length) {
      _simulation = null;
      return;
    }
    if (listEquals([for (final b in old.bubbles) b.share], _shares)) return;
    simulation.setShares(_shares);
    _run();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  BubbleSimulation _ensure(Size size) {
    final current = _simulation;
    if (current != null && current.size == size) return current;
    final created = BubbleSimulation(count: widget.bubbles.length, size: size)
      ..setShares(_shares)
      ..settle();
    _simulation = created;
    return created;
  }

  void _run() {
    final simulation = _simulation;
    if (simulation == null) return;
    if (OrdoMotion.isReduced(context)) {
      simulation.settle();
      _frame.value++;
      return;
    }
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _debt = 0;
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final simulation = _simulation;
    if (simulation == null) return;
    _debt += (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    // После подвисания не догоняем всё сразу: пузыри не «взрываются».
    if (_debt > 0.05) _debt = 0.05;
    while (_debt >= BubbleSimulation.stepSeconds) {
      simulation.step();
      _debt -= BubbleSimulation.stepSeconds;
    }
    _frame.value++;
    if (simulation.isAsleep) _ticker.stop();
  }

  void _down(PointerDownEvent event) {
    final simulation = _simulation;
    final index = simulation?.hit(event.localPosition);
    if (simulation == null || index == null) return;
    simulation.grab(index);
    unawaited(HapticFeedback.selectionClick());
    if (index != widget.selected) widget.onSelected(index);
    _run();
  }

  void _move(PointerMoveEvent event) {
    _simulation?.drag(event.localDelta);
    _run();
  }

  void _up(PointerEvent _) {
    _simulation?.release();
    _run();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final simulation = _ensure(constraints.biggest);
      return Listener(
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: RepaintBoundary(
          child: CustomPaint(
            size: constraints.biggest,
            isComplex: true,
            painter: _BubblesPainter(
              simulation: simulation,
              bubbles: widget.bubbles,
              selected: widget.selected,
              onSelected: widget.onSelected,
              repaint: _frame,
            ),
          ),
        ),
      );
    },
  );
}

class _BubblesPainter extends CustomPainter {
  new({
    required this.simulation,
    required this.bubbles,
    required this.selected,
    required this.onSelected,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final BubbleSimulation simulation;
  final List<OrdoBubble> bubbles;
  final int selected;
  final ValueChanged<int> onSelected;

  /// Подписи раскладываем один раз, дальше только масштабируем холстом.
  late final List<TextPainter> _labels = [
    for (final (i, bubble) in bubbles.indexed)
      TextPainter(
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 3,
        ellipsis: '…',
        text: TextSpan(
          text: '${bubble.label}\n${percent(bubble.share)}',
          style: OrdoTypography.label.copyWith(color: _tone(i).text),
        ),
      )..layout(maxWidth: 104),
  ];

  static String percent(double share) => '${(share * 100).round()}%';

  static OrdoBubbleTone _tone(int i) =>
      OrdoBubbleTone.values[i % OrdoBubbleTone.values.length];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, body) in simulation.bodies.indexed) {
      final tone = _tone(i);
      final radius = body.radius;
      canvas
        ..save()
        ..translate(body.position.dx, body.position.dy)
        ..save()
        ..scale(1 + body.squash, 1 - body.squash);
      final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.5),
            radius: 1.1,
            colors: [tone.light, tone.base],
          ).createShader(rect),
      );
      if (i == selected) {
        canvas.drawCircle(
          Offset.zero,
          radius - 3,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = tone.text.withValues(alpha: 0.55),
        );
      }
      canvas.restore();
      final label = _labels[i];
      final fit =
          (radius * 1.55 / Offset(label.width, label.height).distance * 1.12)
              .clamp(0.5, 1.45);
      canvas.scale(fit);
      label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
      canvas.restore();
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final (i, body) in simulation.bodies.indexed)
          CustomPainterSemantics(
            rect: Rect.fromCircle(center: body.position, radius: body.radius),
            properties: SemanticsProperties(
              label: '${bubbles[i].label}, ${percent(bubbles[i].share)}',
              button: true,
              selected: i == selected,
              textDirection: TextDirection.ltr,
              onTap: () => onSelected(i),
            ),
          ),
      ];

  @override
  bool shouldRepaint(_BubblesPainter old) =>
      old.simulation != simulation ||
      old.selected != selected ||
      !listEquals(
        [for (final b in old.bubbles) (b.label, b.share)],
        [for (final b in bubbles) (b.label, b.share)],
      );

  @override
  bool shouldRebuildSemantics(_BubblesPainter old) => shouldRepaint(old);
}
