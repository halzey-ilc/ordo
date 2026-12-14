import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';

/// Место на орбите: внешний или внутренний круг и угол на нём.
typedef _Seat = ({bool outer, double angle});

/// Арена Торга: товар в центре, магазины кружат вокруг. Ответившие стоят
/// цветными, остальные места ждут с многоточием.
class TorgArena extends StatefulWidget {
  const new({required this.shops, required this.secondsLeft, super.key});

  /// Магазины от лучшей цены к худшей.
  final List<String> shops;

  final int secondsLeft;

  @override
  State<TorgArena> createState() => _TorgArenaState();
}

class _TorgArenaState extends State<TorgArena>
    with SingleTickerProviderStateMixin {
  /// Общий круг всех движений. Делится нацело на каждый период ниже,
  /// поэтому на стыке ничего не прыгает.
  static const _cycle = 234.0;
  static const _outerTurn = 26.0;
  static const _innerTurn = 18.0;

  static const _outer = 140.0;
  static const _inner = 98.0;

  /// Радиус аватара выступает за внешний круг.
  static const double _size = (_outer + 18) * 2;

  /// Места в порядке занятия: лучшая цена сверху.
  static const List<_Seat> _seats = [
    (outer: true, angle: -math.pi / 2),
    (outer: false, angle: -math.pi / 5),
    (outer: true, angle: math.pi * 0.94),
    (outer: true, angle: math.pi * 0.19),
    (outer: false, angle: math.pi * 0.73),
    (outer: false, angle: -math.pi * 0.78),
  ];

  /// Сколько пустых мест ещё «думают».
  static const _waiting = 2;

  late final _clock = AnimationController(
    vsync: this,
    duration: Duration(seconds: _cycle.toInt()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(TorgArena old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.secondsLeft == 0 || OrdoMotion.isReduced(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  double get _seconds => _clock.value * _cycle;

  Offset _at(_Seat seat) {
    final turn = seat.outer ? _seconds / _outerTurn : -_seconds / _innerTurn;
    final angle = seat.angle + turn * 2 * math.pi;
    return Offset(math.cos(angle), math.sin(angle)) *
        (seat.outer ? _outer : _inner);
  }

  @override
  Widget build(BuildContext context) {
    final live = widget.secondsLeft > 0;
    final shops = widget.shops.take(_seats.length).toList();
    final waiting = live ? math.min(_waiting, _seats.length - shops.length) : 0;
    return Center(
      child: SizedBox.square(
        dimension: _size,
        child: RepaintBoundary(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ArenaPainter(
                    _clock,
                    cycle: _cycle,
                    outer: _outer,
                    inner: _inner,
                    live: live,
                  ),
                ),
              ),
              const _Core(),
              for (var i = 0; i < shops.length + waiting; i++)
                AnimatedBuilder(
                  // Магазин держит своё место по имени: новая лучшая цена
                  // не перезапускает появление остальных.
                  key: ValueKey(i < shops.length ? shops[i] : i),
                  animation: _clock,
                  builder: (_, child) =>
                      Transform.translate(offset: _at(_seats[i]), child: child),
                  child: i < shops.length
                      ? _Arrive(
                          child: TorgShopDot(name: shops[i], best: i == 0),
                        )
                      : const _WaitingDot(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Товар в центре, от него идёт янтарный свет.
class _Core extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        center: Alignment(-0.2, -0.3),
        colors: [OrdoColors.torgCore, OrdoColors.torgCoreDeep],
      ),
    ),
    child: SizedBox.square(
      dimension: 92,
      child: Icon(
        OrdoIcons.smartphone,
        size: 44,
        color: OrdoColors.torgCoreLine,
      ),
    ),
  );
}

/// Магазин ответил: кружок вырастает на своём месте.
class _Arrive extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: OrdoMotion.of(context, OrdoMotion.slow),
    curve: OrdoMotion.curve,
    builder: (_, t, child) => Transform.scale(scale: t, child: child),
    child: child,
  );
}

/// Кружок магазина на табло. Цвет постоянный для имени: на арене и в
/// карточке это один и тот же кружок. Лучшая цена — янтарь.
class TorgShopDot extends StatelessWidget {
  const new({required this.name, required this.best, super.key});

  final String name;
  final bool best;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: best
          ? OrdoColors.torgSignal
          : OrdoColors.torgShops[name.codeUnits.fold(0, (a, b) => a + b) %
                OrdoColors.torgShops.length],
      shape: BoxShape.circle,
      boxShadow: best
          ? [
              BoxShadow(
                color: OrdoColors.torgSignal.withValues(alpha: 0.6),
                blurRadius: 16,
              ),
            ]
          : null,
    ),
    child: Text(
      OrdoAvatar.initials(name),
      textScaler: TextScaler.noScaling,
      style: OrdoTypography.caption.copyWith(
        color: OrdoColors.torgBackground,
        fontWeight: OrdoTypography.bold,
      ),
    ),
  );
}

class _WaitingDot extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: OrdoColors.torgBorder,
        shape: BoxShape.circle,
      ),
      child: Text(
        '…',
        textScaler: TextScaler.noScaling,
        style: OrdoTypography.caption.copyWith(
          color: OrdoColors.torgDim,
          fontWeight: OrdoTypography.bold,
        ),
      ),
    ),
  );
}

class _ArenaPainter extends CustomPainter {
  new(
    this.clock, {
    required this.cycle,
    required this.outer,
    required this.inner,
    required this.live,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final double cycle;
  final double outer;
  final double inner;
  final bool live;

  static const double _core = 46;
  static const _beamTurn = 3.25;

  /// Период пульса: 234 / 2,34 — ровно сто ударов за круг.
  static const _pulse = 2.34;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final seconds = clock.value * cycle;
    canvas.translate(center.dx, center.dy);
    _dashed(
      canvas,
      outer,
      seconds / 26,
      OrdoColors.torgSignal.withValues(alpha: 0.28),
    );
    _dashed(
      canvas,
      inner,
      -seconds / 18,
      OrdoColors.surface.withValues(alpha: 0.14),
    );
    if (live) _beam(canvas, seconds);
    _glow(canvas, seconds);
  }

  /// Пунктир крутится вместе с магазинами: видно, что круг живой.
  void _dashed(Canvas canvas, double radius, double turn, Color color) {
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final count = (2 * math.pi * radius / 8).round();
    final step = 2 * math.pi / count;
    final path = Path();
    for (var i = 0; i < count; i++) {
      path.addArc(rect, turn * 2 * math.pi + i * step, step / 2);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color,
    );
  }

  void _beam(Canvas canvas, double seconds) {
    final rect = Rect.fromCircle(center: Offset.zero, radius: outer);
    const sweep = math.pi * 70 / 180;
    canvas
      ..save()
      ..rotate(seconds / _beamTurn * 2 * math.pi)
      ..drawArc(
        rect,
        0,
        sweep,
        true,
        Paint()
          ..shader = SweepGradient(
            endAngle: sweep,
            colors: [
              OrdoColors.torgSignal.withValues(alpha: 0),
              OrdoColors.torgSignal.withValues(alpha: 0.3),
              OrdoColors.torgSignal.withValues(alpha: 0),
            ],
            stops: const [0, 0.72, 1],
          ).createShader(rect),
      )
      ..restore();
  }

  /// Свечение товара дышит, от него расходятся две волны.
  void _glow(Canvas canvas, double seconds) {
    final beat = live
        ? (1 - math.cos(seconds / _pulse * 2 * math.pi)) / 2
        : 0.0;
    final radius = _core + 34 + 18 * beat;
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            OrdoColors.torgSignal.withValues(alpha: 0.5 + 0.2 * beat),
            OrdoColors.torgSignal.withValues(alpha: 0),
          ],
          stops: const [0.5, 1],
        ).createShader(rect),
    );
    if (!live) return;
    for (final shift in const [0.0, 0.5]) {
      final t = (seconds / _pulse + shift) % 1;
      canvas.drawCircle(
        Offset.zero,
        _core * (0.4 + 1.2 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = OrdoColors.torgSignal.withValues(alpha: 0.5 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_ArenaPainter old) => old.live != live;
}

/// Лучшая цена табло: новое число выезжает снизу, старое уходит вверх.
class TorgPrice extends StatelessWidget {
  const new({required this.price, super.key});

  final Money price;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedSwitcher(
      duration: OrdoMotion.of(context, OrdoMotion.slow),
      switchInCurve: OrdoMotion.curve,
      switchOutCurve: OrdoMotion.curve.flipped,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: Offset(0, child.key == ValueKey(price) ? 1 : -1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
      child: Text(
        // Валюта стоит на кнопке и в подписи, табло держит число.
        price.format().replaceFirst(RegExp(r'\s\S+$'), ''),
        semanticsLabel: price.format(),
        key: ValueKey(price),
        textAlign: TextAlign.center,
        style: OrdoTypography.largeTitle.copyWith(
          fontSize: 46,
          color: OrdoColors.torgSignal,
          height: 54 / 46,
          letterSpacing: -1,
          shadows: [
            Shadow(
              color: OrdoColors.torgSignal.withValues(alpha: 0.45),
              blurRadius: 24,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Карточка предложения: прилетает от арены, у выбранной по краю бежит
/// янтарь.
class TorgOfferFrame extends StatefulWidget {
  const new({required this.selected, required this.child, super.key});

  final bool selected;
  final Widget child;

  @override
  State<TorgOfferFrame> createState() => _TorgOfferFrameState();
}

class _TorgOfferFrameState extends State<TorgOfferFrame>
    with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(TorgOfferFrame old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (!widget.selected || OrdoMotion.isReduced(context)) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: OrdoMotion.of(context, OrdoMotion.slow),
    curve: OrdoMotion.curve,
    builder: (_, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, -72 * (1 - t)),
        child: child,
      ),
    ),
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _spin,
        builder: (_, child) => Container(
          padding: const EdgeInsets.all(OrdoSpacing.md),
          decoration: BoxDecoration(
            color: OrdoColors.torgSurface,
            borderRadius: OrdoRadii.lgAll,
            border: widget.selected
                ? GradientBoxBorder(turn: _spin.value)
                : Border.all(color: OrdoColors.torgBorder, width: 2),
          ),
          child: child,
        ),
        child: widget.child,
      ),
    ),
  );
}

/// Минута торга: кольцо тает, внутри секунды.
class TorgTimer extends StatelessWidget {
  const new({required this.progress, required this.secondsLeft, super.key});

  /// Доля оставшегося времени, от 1 до 0.
  final double progress;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: OrdoSizes.controlSmall,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 3,
            color: OrdoColors.torgSignal,
            backgroundColor: OrdoColors.torgBorder,
          ),
        ),
        Text(
          '0:${secondsLeft.toString().padLeft(2, '0')}',
          style: OrdoTypography.caption.copyWith(color: OrdoColors.torgText),
        ),
      ],
    ),
  );
}

/// Фон табло: янтарный отсвет над ареной и тонкая сетка.
class TorgBackdrop extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: OrdoGradients.torgBoard),
    child: CustomPaint(painter: const _GridPainter(), child: child),
  );
}

class _GridPainter extends CustomPainter {
  const new();

  static const double _step = 26;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = OrdoColors.surface.withValues(alpha: 0.025);
    for (var x = _step; x < size.width; x += _step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = _step; y < size.height; y += _step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

/// Рамка выбранного предложения: янтарь переливается в красный.
class GradientBoxBorder extends BoxBorder {
  const new({this.width = 2, this.turn = 0});

  final double width;

  /// Доля оборота, на которую сдвинут перелив.
  final double turn;

  @override
  BorderSide get top => BorderSide.none;

  @override
  BorderSide get bottom => BorderSide.none;

  @override
  bool get isUniform => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    TextDirection? textDirection,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
  }) {
    canvas.drawRRect(
      (borderRadius ?? BorderRadius.zero).toRRect(rect).deflate(width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = SweepGradient(
          transform: GradientRotation(turn * 2 * math.pi),
          colors: const [
            OrdoColors.torgSignal,
            OrdoColors.torgDanger,
            OrdoColors.accentTop,
            OrdoColors.torgSignal,
          ],
        ).createShader(rect),
    );
  }

  @override
  ShapeBorder scale(double t) =>
      GradientBoxBorder(width: width * t, turn: turn);
}

/// Капсула в шапке Торга: «Торг live» с красной точкой, чей сейчас ход.
class TorgPill extends StatelessWidget {
  const new({required this.text, required this.live, super.key});

  final String text;
  final bool live;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.md,
      vertical: OrdoSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: OrdoColors.torgSurface,
      borderRadius: OrdoRadii.pillAll,
      border: Border.all(color: OrdoColors.torgSignal.withValues(alpha: 0.4)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: OrdoSpacing.sm,
      children: [
        if (live)
          const CircleAvatar(radius: 4, backgroundColor: OrdoColors.torgDanger),
        Text(
          text,
          style: OrdoTypography.caption.copyWith(
            color: OrdoColors.torgSignal,
            fontWeight: OrdoTypography.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    ),
  );
}
