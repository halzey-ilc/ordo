import 'package:flutter/widgets.dart';

/// Сплошной замок инкогнито: контурный на маленьком размере теряется.
class OrdoLockMark extends StatelessWidget {
  const new({required this.size, required this.color, super.key});

  /// Высота знака.
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * 13 / 15, size),
    painter: _LockPainter(color),
  );
}

class _LockPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 13, size.height / 15)
      ..drawRRect(
        RRect.fromLTRBR(0, 6, 13, 15, const Radius.circular(1.5)),
        Paint()..color = color,
      )
      ..drawPath(
        Path()
          ..moveTo(3, 7)
          ..lineTo(3, 4.5)
          ..arcToPoint(
            const Offset(10, 4.5),
            radius: const Radius.circular(3.5),
          )
          ..lineTo(10, 7),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_LockPainter old) => old.color != color;
}
