import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';

/// Фон переписки: мягкий переход цвета и негромкий рисунок.
///
/// Рисунок в своём слое: при прокрутке сообщений он не перерисовывается.
class ChatBackdrop extends StatelessWidget {
  const new({required this.skin, required this.child, super.key});

  final ChatSkin skin;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(
          painter: ChatPatternPainter(skin.palette, skin.pattern),
          isComplex: true,
        ),
      ),
      child,
    ],
  );
}

class ChatPatternPainter extends CustomPainter {
  const new(this.palette, this.pattern, {this.scale = 1});

  final ChatPalette palette;
  final ChatPattern pattern;

  /// Меньше единицы — для маленького образца в настройках.
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..shader = palette.backdrop.createShader(rect),
    );
    if (pattern == ChatPattern.plain) return;
    canvas
      ..save()
      ..clipRect(rect)
      ..scale(scale);
    final area = size / scale;
    final line = Paint()
      ..color = palette.pattern
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    switch (pattern) {
      case ChatPattern.things:
        _things(canvas, area);
      case ChatPattern.ornament:
        _ornament(canvas, area, line);
      case ChatPattern.waves:
        _waves(canvas, area, line);
      case ChatPattern.stars:
        _stars(canvas, area);
      case ChatPattern.dots:
        _dots(canvas, area);
      case ChatPattern.plain:
    }
    canvas.restore();
  }

  static const List<IconData> _icons = [
    OrdoIcons.smartphone,
    OrdoIcons.shoppingBagOutlined,
    OrdoIcons.chatBubbleOutline,
    OrdoIcons.headphonesOutlined,
    OrdoIcons.favoriteBorder,
    OrdoIcons.localOfferOutlined,
    OrdoIcons.photoCameraOutlined,
    OrdoIcons.storefrontOutlined,
    OrdoIcons.sentimentSmile,
    OrdoIcons.inventory2Outlined,
    OrdoIcons.thumbUpOutlined,
    OrdoIcons.handshakeOutlined,
  ];

  /// Вещи магазина вразброс, каждая чуть повёрнута.
  void _things(Canvas canvas, Size area) {
    const step = 58.0;
    final glyphs = [
      for (final icon in _icons)
        TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              fontSize: 26,
              color: palette.pattern,
            ),
          ),
        )..layout(),
    ];
    var row = 0;
    for (var y = step / 2; y < area.height + step; y += step, row++) {
      var column = 0;
      for (
        var x = row.isEven ? step / 2 : step;
        x < area.width + step;
        x += step, column++
      ) {
        final i = (row * 5 + column * 7) % glyphs.length;
        // Угол от места, а не случайный: фон не дрожит при перерисовке.
        final angle = ((row * 37 + column * 53) % 50 - 25) * pi / 180;
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(angle);
        glyphs[i].paint(canvas, const Offset(-13, -13));
        canvas.restore();
      }
    }
    for (final glyph in glyphs) {
      glyph.dispose();
    }
  }

  /// «Кочкор мүйүз» — бараний рог, главный мотив кыргызского узора.
  void _ornament(Canvas canvas, Size area, Paint line) {
    const step = 84.0;
    final horns = Path();
    for (final side in const [-1.0, 1.0]) {
      horns
        ..moveTo(0, 22)
        ..cubicTo(0, 2, side * 6, -14, side * 19, -14)
        ..cubicTo(side * 31, -14, side * 32, 4, side * 20, 5)
        ..cubicTo(side * 12, 5, side * 12, -5, side * 19, -5);
    }
    horns
      ..moveTo(0, -26)
      ..lineTo(5, -20)
      ..lineTo(0, -14)
      ..lineTo(-5, -20)
      ..close();
    var row = 0;
    for (var y = step / 2; y < area.height + step; y += step * 0.8, row++) {
      for (
        var x = row.isEven ? step / 2 : 0.0;
        x < area.width + step;
        x += step
      ) {
        canvas
          ..save()
          ..translate(x, y)
          // Ряды смотрят навстречу, как на ковре.
          ..scale(1, row.isEven ? 1 : -1)
          ..drawPath(horns, line)
          ..restore();
      }
    }
  }

  void _waves(Canvas canvas, Size area, Paint line) {
    const step = 36.0;
    const half = 30.0;
    var row = 0;
    for (var y = step / 2; y < area.height + step; y += step, row++) {
      final path = Path()..moveTo(row.isEven ? -half : -half * 2, y);
      for (var x = 0.0; x < area.width + half * 4; x += half * 2) {
        path
          ..relativeQuadraticBezierTo(half / 2, -11, half, 0)
          ..relativeQuadraticBezierTo(half / 2, 11, half, 0);
      }
      canvas.drawPath(path, line);
    }
  }

  void _stars(Canvas canvas, Size area) {
    // Зерно постоянное: звёзды стоят на месте.
    final random = Random(7);
    final paint = Paint();
    final count = (area.width * area.height / 2600).round();
    for (var i = 0; i < count; i++) {
      final at = Offset(
        random.nextDouble() * area.width,
        random.nextDouble() * area.height,
      );
      final bright = random.nextDouble();
      paint.color = Color.lerp(
        palette.pattern,
        palette.dim,
        // На светлом фоне звёзды без этого не видны.
        bright > 0.85 ? 0.45 : (palette.dark ? 0 : 0.25),
      )!;
      if (bright > 0.9) {
        final r = 3 + random.nextDouble() * 2;
        canvas.drawPath(
          Path()
            ..moveTo(at.dx, at.dy - r)
            ..quadraticBezierTo(at.dx, at.dy, at.dx + r, at.dy)
            ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + r)
            ..quadraticBezierTo(at.dx, at.dy, at.dx - r, at.dy)
            ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - r),
          paint,
        );
      } else {
        canvas.drawCircle(at, 0.7 + random.nextDouble(), paint);
      }
    }
  }

  void _dots(Canvas canvas, Size area) {
    final paint = Paint()..color = palette.pattern;
    for (var y = 11.0; y < area.height; y += 22) {
      for (var x = 11.0; x < area.width; x += 22) {
        canvas.drawCircle(Offset(x, y), 1.4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(ChatPatternPainter old) =>
      old.palette != palette || old.pattern != pattern || old.scale != scale;
}
