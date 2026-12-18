import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';

part 'torg_arena_painter.dart';
part 'torg_arena_pieces.dart';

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
