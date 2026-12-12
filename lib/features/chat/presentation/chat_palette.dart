import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';

/// Цвета переписки. Инкогнито тёмный целиком: с обычным чатом его не
/// спутать, даже мельком взглянув на экран.
enum ChatPalette {
  light(
    background: OrdoColors.chatBackground,
    dots: OrdoColors.chatDots,
    bar: OrdoColors.surface,
    line: OrdoColors.border,
    mine: OrdoColors.chatMine,
    other: OrdoColors.surface,
    text: OrdoColors.graphite,
    dim: OrdoColors.muted,
    action: OrdoColors.primary,
    field: OrdoColors.surface,
  ),
  incognito(
    background: OrdoColors.torgBackground,
    dots: OrdoColors.torgBackground,
    bar: OrdoColors.torgSurface,
    line: OrdoColors.torgBorder,
    mine: OrdoColors.primary,
    other: OrdoColors.torgSurfaceRaised,
    text: OrdoColors.torgText,
    dim: OrdoColors.torgDim,
    action: OrdoColors.torgSuccess,
    field: OrdoColors.torgSurfaceRaised,
  ),

  /// Время и галочки поверх видео: всегда белые, под ними тёмная капсула.
  onMedia(
    background: OrdoColors.night,
    dots: OrdoColors.night,
    bar: OrdoColors.night,
    line: OrdoColors.night,
    mine: OrdoColors.night,
    other: OrdoColors.night,
    text: OrdoColors.onGraphite,
    dim: OrdoColors.onGraphite,
    action: OrdoColors.onGraphite,
    field: OrdoColors.night,
  );

  new({
    required this.background,
    required this.dots,
    required this.bar,
    required this.line,
    required this.mine,
    required this.other,
    required this.text,
    required this.dim,
    required this.action,
    required this.field,
  });

  final Color background;
  final Color dots;
  final Color bar;
  final Color line;
  final Color mine;
  final Color other;
  final Color text;
  final Color dim;

  /// Ссылки, прочитанные галочки, подпись «инкогнито».
  final Color action;
  final Color field;
}

/// Фон переписки в мелкую точку.
class ChatBackdrop extends StatelessWidget {
  const new({required this.palette, required this.child, super.key});

  final ChatPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: palette.background,
    child: RepaintBoundary(
      child: CustomPaint(painter: _Dots(palette.dots), child: child),
    ),
  );
}

class _Dots extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 11.0; y < size.height; y += 22) {
      for (var x = 11.0; x < size.width; x += 22) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}
