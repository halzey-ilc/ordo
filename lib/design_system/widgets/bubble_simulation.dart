import 'dart:math' as math;
import 'dart:ui';

/// Один пузырь: положение, скорость и две пружины — радиус и сжатие.
class BubbleBody {
  new(this.position) : previous = position;

  Offset position;

  /// Место на прошлом шаге: между шагами рисуем промежуточное положение.
  Offset previous;
  Offset velocity = Offset.zero;

  double radius = 0;
  double previousRadius = 0;

  /// Где рисовать, когда от прошлого шага прошла доля [t].
  Offset positionAt(double t) => Offset.lerp(previous, position, t)!;
  double radiusAt(double t) => lerpDouble(previousRadius, radius, t)!;

  double _radiusSpeed = 0;

  /// Сжатие под пальцем: 0 — круг, 0,1 — шире и ниже на десятую.
  double squash = 0;
  double _squashSpeed = 0;
}

/// Физика «живых пузырей» без Flutter-виджетов: притяжение к центру,
/// столкновения, бросок и желейное сжатие.
///
/// Скорость выводится из положения после столкновений: прижатые друг к
/// другу пузыри сами успокаиваются, а не выталкиваются каждый кадр.
///
/// Шаг постоянный ([stepSeconds]), поэтому поведение одинаково на 60 и
/// 120 Гц. Когда всё успокоилось, [isAsleep] разрешает остановить кадры:
/// на дешёвом телефоне экран не должен греть батарею ради красоты.
class BubbleSimulation {
  new({required int count, required this.size})
    : bodies = [for (var i = 0; i < count; i++) BubbleBody(_start(i, size))],
      _targets = List.filled(count, 0);

  /// Новый набор из прежних пузырей: знакомые доплывают на новое место,
  /// новые (`null`) вырастают с нуля.
  new from({required List<BubbleBody?> known, required this.size})
    : bodies = [
        for (final (i, body) in known.indexed)
          body ?? BubbleBody(_start(i, size)),
      ],
      _targets = List.filled(known.length, 0);

  static const double stepSeconds = 1 / 60;

  /// Меньше подпись в пузырь не помещается и пальцем не попасть.
  static const double minRadius = 32;

  /// Доля площади поля, занятая пузырями.
  static const double _fill = 0.44;
  static const double _gap = 4;
  static const double _maxSpeed = 24;

  final List<BubbleBody> bodies;
  final Size size;
  List<double> _targets;
  int? _grabbed;
  Offset _finger = Offset.zero;
  double _time = 0;
  double _idle = 0;

  /// Спираль вокруг центра: тела не стартуют из одной точки.
  static Offset _start(int i, Size size) {
    final angle = i * 2.4;
    final distance = 40.0 * math.sqrt(i + 0.5);
    return size.center(Offset.zero) +
        Offset(math.cos(angle), math.sin(angle)) * distance;
  }

  /// Радиус, к которому пузырь [index] стремится.
  double targetRadius(int index) => _targets[index];

  bool get isAsleep => _grabbed == null && _idle > 0.4;

  void _wake() => _idle = 0;

  /// Площадь пузыря пропорциональна доле: глаз сравнивает площади.
  void setShares(List<double> shares) {
    final total = shares.fold<double>(0, (a, b) => a + b);
    final area = size.width * size.height * _fill;
    _targets = [
      for (final share in shares)
        math.max(
          minRadius,
          total <= 0 ? minRadius : math.sqrt(area * share / total / math.pi),
        ),
    ];
    _wake();
  }

  /// Проиграть раскладку заранее, чтобы пузыри появились уже собранными.
  void settle([int steps = 400]) {
    for (var i = 0; i < steps; i++) {
      step();
    }
    _wake();
  }

  int? hit(Offset point) {
    for (var i = bodies.length - 1; i >= 0; i--) {
      final body = bodies[i];
      if ((point - body.position).distance <= body.radius) return i;
    }
    return null;
  }

  /// Палец коснулся пузыря: он сжимается, соседи отскакивают.
  void grab(int index) {
    _grabbed = index;
    final grabbed = bodies[index].._squashSpeed += 0.045;
    _finger = grabbed.position;
    for (final body in bodies) {
      if (identical(body, grabbed)) continue;
      final away = body.position - grabbed.position;
      body.velocity += away / math.max(1, away.distance) * 2.2;
    }
    _wake();
  }

  void drag(Offset delta) {
    if (_grabbed == null) return;
    _finger += delta;
    _wake();
  }

  void release() {
    _grabbed = null;
    _wake();
  }

  void step() {
    _time += stepSeconds;
    final center = size.center(Offset.zero);
    for (final (i, body) in bodies.indexed) {
      body
        ..previous = body.position
        ..previousRadius = body.radius
        .._radiusSpeed =
            (body._radiusSpeed + (_targets[i] - body.radius) * 0.045) * 0.76
        ..radius += body._radiusSpeed
        .._squashSpeed = (body._squashSpeed - body.squash * 0.12) * 0.85
        ..squash += body._squashSpeed;
      if (i == _grabbed) {
        // Пузырь тянется за пальцем: события касания идут рывками.
        body.position += (_finger - body.position) * 0.5;
        continue;
      }
      var velocity = (body.velocity + (center - body.position) * 0.0014) * 0.94;
      final speed = velocity.distance;
      if (speed > _maxSpeed) velocity = velocity * (_maxSpeed / speed);
      body
        ..velocity = velocity
        ..position += velocity;
    }
    for (var pass = 0; pass < 6; pass++) {
      _collide();
      _keepInside();
    }
    var motion = 0.0;
    for (final body in bodies) {
      final moved = body.position - body.previous;
      final hit = (body.velocity - moved).distance;
      if (hit > 2) body._squashSpeed += math.min(hit, 12) * 0.002;
      body.velocity = moved;
      motion = [
        motion,
        moved.distance,
        body._radiusSpeed.abs(),
        body._squashSpeed.abs() * 100,
      ].reduce(math.max);
    }
    _idle = motion < 0.04 ? _idle + stepSeconds : 0;
  }

  void _collide() {
    for (var i = 0; i < bodies.length; i++) {
      for (var j = i + 1; j < bodies.length; j++) {
        final a = bodies[i];
        final b = bodies[j];
        final between = b.position - a.position;
        final distance = math.max(0.01, between.distance);
        final overlap = a.radius + b.radius + _gap - distance;
        if (overlap <= 0) continue;
        final normal = between / distance;
        // Большой пузырь тяжелее; тот, что держит палец, неподвижен.
        final massA = i == _grabbed ? 1e6 : a.radius * a.radius + 1;
        final massB = j == _grabbed ? 1e6 : b.radius * b.radius + 1;
        final shareA = massB / (massA + massB);
        // Раздвигаем не до конца: остаток уйдёт за следующие проходы мягко.
        final push = normal * overlap * 0.7;
        a.position -= push * shareA;
        b.position += push * (1 - shareA);
      }
    }
  }

  void _keepInside() {
    for (final body in bodies) {
      final r = body.radius;
      body.position = Offset(
        clampDouble(body.position.dx, r, math.max(r, size.width - r)),
        clampDouble(body.position.dy, r, math.max(r, size.height - r)),
      );
    }
  }

  /// Время внутри симуляции, секунды.
  double get time => _time;
}
