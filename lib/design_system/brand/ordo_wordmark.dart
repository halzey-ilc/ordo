import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/brand/ordo_mark.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Слово «ordo»: первая буква — знак, остальные начерчены той же линией.
///
/// Рисуется кодом, а не шрифтом: буквы повторяют толщину и скругления знака.
class OrdoWordmark extends StatelessWidget {
  const new({this.height = 40, this.ink = OrdoColors.primary, super.key});

  /// На тёмном и бирюзовом фоне.
  const new onDark({this.height = 40, super.key}) : ink = OrdoColors.onGraphite;

  /// Высота вместе с выносом буквы «d».
  final double height;

  /// Цвет букв; первая половина знака всегда шафрановая.
  final Color ink;

  static const Size _field = Size(191, 66);

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Ordo',
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(height * _field.width / _field.height, height),
        painter: _WordPainter(ink),
      ),
    ),
  );
}

class _WordPainter extends CustomPainter {
  const new(this.ink);

  final Color ink;

  static const double _stroke = 7.6;
  static const double _bowl = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..save()
      ..scale(size.height / OrdoWordmark._field.height)
      ..drawPath(
        Path()
          ..moveTo(70, 56)
          ..lineTo(70, 38)
          ..arcToPoint(
            const Offset(84.5, 21.6),
            radius: const Radius.circular(16),
          ),
        line,
      )
      ..drawCircle(const Offset(114, 38), _bowl, line)
      ..drawLine(const Offset(132, 4), const Offset(132, 56), line)
      ..drawCircle(const Offset(168, 38), _bowl, line)
      // Знак чуть выше строчных: круглая форма на вид меньше прямой.
      ..translate(0, 10.2)
      ..scale(_stroke / (OrdoMarkPainter.stroke + 0.2));
    final mark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = OrdoMarkPainter.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(OrdoMarkPainter.second, mark..color = ink)
      ..drawPath(OrdoMarkPainter.first, mark..color = OrdoColors.accent)
      ..restore();
  }

  @override
  bool shouldRepaint(_WordPainter old) => old.ink != ink;
}
