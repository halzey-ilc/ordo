import 'dart:math' as math;
import 'dart:ui';

/// Один пузырь: положение, скорость и две пружины — радиус и сжатие.
class BubbleBody {
  new(this.position);

  Offset position;
  Offset velocity = Offset.zero;

  double radius = 0;
  double _radiusSpeed = 0;

  /// Сжатие под пальцем: 0 — круг, 0,1 — шире и ниже на десятую.
  double squash = 0;
  double _squashSpeed = 0;
}

/// Физика «живых пузырей» без Flutter-виджетов: притяжение к центру,
/// столкновения, бросок и желейное сжатие.
///
/// Шаг постоянный ([stepSeconds]), поэтому поведение одинаково на 60 и
/// 120 Гц. Когда всё успокоилось, [isAsleep] разрешает остановить кадры:
/// на дешёвом телефоне экран не должен греть батарею ради красоты.
class BubbleSimulation {
  new({required int count, required this.size})
    : bodies = [for (var i = 0; i < count; i++) BubbleBody(_start(i, size))],
      _targets = List.filled(count, 0);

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
  double _time = 0;
  double _idle = 0;

  /// Спираль вокруг центра: тела не стартуют из одной точки.
  static Offset _start(int i, Size size) {
    final angle = i * 2.4;
    final distance = 40.0 * math.sqrt(i + 0.5);
    return size.center(Offset.zero) +
        Offset(math.cos(angle), math.sin(angle)) * distance;
  }

  bool get isAsleep => _grabbed == null && _idle > 1.5;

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
    final grabbed = bodies[index].._squashSpeed += 0.12;
    for (final body in bodies) {
      if (identical(body, grabbed)) continue;
      final away = body.position - grabbed.position;
      body.velocity += away / math.max(1, away.distance) * 4;
    }
    _wake();
  }

  void drag(Offset delta) {
    final index = _grabbed;
    if (index == null) return;
    bodies[index]
      ..position += delta
      ..velocity = delta * 0.8;
    _wake();
  }

  void release() {
    _grabbed = null;
    _wake();
  }

  void step() {
    _time += stepSeconds;
    final center = size.center(Offset.zero);
    var energy = 0.0;
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      body
        .._radiusSpeed =
            (body._radiusSpeed + (_targets[i] - body.radius) * 0.06) * 0.8
        ..radius += body._radiusSpeed
        .._squashSpeed = (body._squashSpeed - body.squash * 0.16) * 0.86
        ..squash += body._squashSpeed;
      energy += body._radiusSpeed.abs() + body._squashSpeed.abs() * 100;
      if (i == _grabbed) continue;
      var velocity = (body.velocity + (center - body.position) * 0.0012) * 0.97;
      final speed = velocity.distance;
      if (speed > _maxSpeed) velocity = velocity * (_maxSpeed / speed);
      body
        ..velocity = velocity
        ..position += velocity;
    }
    final before = [for (final body in bodies) body.position];
    for (var pass = 0; pass < 4; pass++) {
      _collide();
      _keepInside();
    }
    // Покой считаем по скорости: прижатые друг к другу пузыри чуть дышат.
    for (var i = 0; i < bodies.length; i++) {
      energy += math.max(
        0,
        bodies[i].velocity.distance -
            (bodies[i].position - before[i]).distance -
            0.12,
      );
    }
    _idle = energy < 0.05 ? _idle + stepSeconds : 0;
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
        final massA = i == _grabbed ? 1e6 : a.radius * a.radius;
        final massB = j == _grabbed ? 1e6 : b.radius * b.radius;
        final shareA = massB / (massA + massB);
        a.position -= normal * overlap * shareA;
        b.position += normal * overlap * (1 - shareA);
        final relative = b.velocity - a.velocity;
        final closing = relative.dx * normal.dx + relative.dy * normal.dy;
        if (closing >= 0) continue;
        a.velocity += normal * closing * shareA * 1.4;
        b.velocity -= normal * closing * (1 - shareA) * 1.4;
        if (closing < -1.2) {
          a._squashSpeed += closing * 0.006;
          b._squashSpeed += closing * 0.006;
        }
      }
    }
  }

  void _keepInside() {
    for (final body in bodies) {
      final r = body.radius;
      final x = clampDouble(body.position.dx, r, math.max(r, size.width - r));
      final y = clampDouble(body.position.dy, r, math.max(r, size.height - r));
      if (x != body.position.dx) {
        body.velocity = Offset(-body.velocity.dx * 0.7, body.velocity.dy);
      }
      if (y != body.position.dy) {
        body.velocity = Offset(body.velocity.dx, -body.velocity.dy * 0.7);
      }
      body.position = Offset(x, y);
    }
  }

  /// Время внутри симуляции, секунды.
  double get time => _time;
}
