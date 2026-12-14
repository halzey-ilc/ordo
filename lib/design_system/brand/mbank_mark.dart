import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/brand/mbank_mark_path.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Знак MBank на белой плитке. Контуры и цвета из официального файла банка:
/// знак не перекрашиваем и не искажаем.
class MbankMark extends StatelessWidget {
  const new({this.size = 40, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      // Плитка белая и на белой карточке: край держит тонкая линия.
      decoration: BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: OrdoColors.surfaceSunken),
      ),
      padding: EdgeInsets.all(size * 0.2),
      child: const CustomPaint(painter: _MbankPainter()),
    ),
  );
}

class _MbankPainter extends CustomPainter {
  const new();

  static final Path _green = mbankGreen();
  static final Path _yellow = mbankYellow();

  /// Обе половины вместе: высота верхнего края в файле — 628.
  static final Rect _box = _green.getBounds().expandToInclude(
    _yellow.getBounds(),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _box.longestSide;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_box.center.dx, -_box.center.dy)
      ..drawPath(
        _green,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: OrdoColors.mbankGreen,
          ).createShader(_green.getBounds()),
      )
      ..drawPath(_yellow, Paint()..color = OrdoColors.mbankYellow);
  }

  @override
  bool shouldRepaint(_MbankPainter old) => false;
}
