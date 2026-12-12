import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:qr/qr.dart';

/// QR-код из строки. Рисуем сами: пакету `qr` нужно только кодирование.
class QrCodeView extends StatelessWidget {
  const new({required this.data, this.size = 220, super.key});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = QrImage(
      QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
    );
    return Semantics(
      image: true,
      label: data,
      child: Container(
        // Белое поле вокруг кода нужно сканеру, чтобы найти края.
        padding: const EdgeInsets.all(OrdoSpacing.md),
        color: const Color(0xFFFFFFFF),
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _QrPainter(image)),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  new(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final count = image.moduleCount;
    final cell = size.shortestSide / count;
    final paint = Paint()..color = const Color(0xFF000000);
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (image.isDark(row, col)) {
          // +0.5: без перекрытия между клетками видны светлые швы.
          canvas.drawRect(
            Rect.fromLTWH(col * cell, row * cell, cell + 0.5, cell + 0.5),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.image != image;
}
