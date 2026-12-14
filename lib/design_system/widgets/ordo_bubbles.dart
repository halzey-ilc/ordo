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
  final _frame = ValueNotifier<double>(1);
  BubbleSimulation? _simulation;
  Duration _last = Duration.zero;
  double _debt = 0;

  List<double> get _shares => [for (final b in widget.bubbles) b.share];

  @override
  void didUpdateWidget(OrdoBubbles old) {
    super.didUpdateWidget(old);
    final simulation = _simulation;
    if (simulation == null) return;
    if (listEquals(
      [for (final b in old.bubbles) (b.label, b.share)],
      [for (final b in widget.bubbles) (b.label, b.share)],
    )) {
      return;
    }
    // Другой период: пузырь того же товара остаётся собой и доплывает.
    final known = {
      for (final (i, b) in old.bubbles.indexed) b.label: simulation.bodies[i],
    };
    _simulation = BubbleSimulation.from(
      known: [for (final b in widget.bubbles) known[b.label]],
      size: simulation.size,
    )..setShares(_shares);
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
    _bloom();
    return created;
  }

  /// Первое появление: пузыри собраны, но вырастают с нуля.
  void _bloom() {
    if (OrdoMotion.isReduced(context)) return;
    for (final body in _simulation!.bodies) {
      body
        ..radius *= 0.2
        ..previousRadius = body.radius;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run();
    });
  }

  void _run() {
    final simulation = _simulation;
    if (simulation == null) return;
    if (OrdoMotion.isReduced(context)) {
      simulation.settle();
      _frame.value = _frame.value == 1 ? 0.999 : 1;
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
    // Экран и физика идут в разном темпе: рисуем долю между шагами.
    final next = (_debt / BubbleSimulation.stepSeconds).clamp(0.0, 1.0);
    _frame.value = next == _frame.value ? next + 1e-9 : next;
    if (simulation.isAsleep) {
      _ticker.stop();
      _frame.value = 1;
    }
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
              frame: _frame,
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
    required this.frame,
  }) : super(repaint: frame);

  /// Доля пути между двумя шагами физики.
  final ValueListenable<double> frame;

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

  /// Шейдеры единичного круга: в кадре только растягиваем холст.
  late final List<Paint> _fills = [
    for (var i = 0; i < bubbles.length; i++)
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.5),
          radius: 1.1,
          colors: [_tone(i).light, _tone(i).base],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
  ];

  static final Paint _gloss = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.center,
      colors: [Color(0x59FFFFFF), Color(0x00FFFFFF)],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));

  static String percent(double share) => '${(share * 100).round()}%';

  static OrdoBubbleTone _tone(int i) =>
      OrdoBubbleTone.values[i % OrdoBubbleTone.values.length];

  @override
  void paint(Canvas canvas, Size size) {
    final t = frame.value.clamp(0.0, 1.0);
    for (final (i, body) in simulation.bodies.indexed) {
      final tone = _tone(i);
      final radius = body.radiusAt(t);
      if (radius < 1) continue;
      final position = body.positionAt(t);
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..save()
        ..scale(radius * (1 + body.squash), radius * (1 - body.squash))
        ..drawCircle(Offset.zero, 1, _fills[i])
        // Блик сверху: пузырь выглядит объёмным.
        ..drawOval(const Rect.fromLTRB(-0.72, -0.94, 0.72, 0.1), _gloss);
      if (i == selected) {
        canvas.drawCircle(
          Offset.zero,
          1 - 3 / radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5 / radius
            ..color = tone.text.withValues(alpha: 0.55),
        );
      }
      canvas.restore();
      // Размер подписи — по итоговому радиусу: буквы нового размера на
      // каждом кадре роста видеочип рисует заново, и кадры опаздывают.
      final target = simulation.targetRadius(i);
      if (radius < target * 0.7) {
        canvas.restore();
        continue;
      }
      final label = _labels[i];
      final fit =
          (target * 1.55 / Offset(label.width, label.height).distance * 1.12)
              .clamp(0.0, 1.45);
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
