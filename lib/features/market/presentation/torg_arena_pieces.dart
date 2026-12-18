part of 'torg_arena.dart';

// Детали экрана Торга: цена, рамка предложения, таймер, фон, плашка.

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
