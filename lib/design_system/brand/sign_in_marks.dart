import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/brand/sign_in_mark_paths.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Чей знак на кнопке входа.
enum SignInBrand { whatsapp, telegram, google }

/// Форму и цвета задают владельцы знаков: перекрашивать их под Ordo нельзя.
class SignInMark extends StatelessWidget {
  const new(this.brand, {this.size = 24, super.key});

  final SignInBrand brand;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SignInMarkPainter(brand),
    ),
  );
}

class _SignInMarkPainter extends CustomPainter {
  const new(this.brand);

  final SignInBrand brand;

  @override
  void paint(Canvas canvas, Size size) {
    final field = brand == SignInBrand.google ? 48.0 : 24.0;
    canvas
      ..save()
      ..scale(size.shortestSide / field);
    void fill(Path path, Color color) =>
        canvas.drawPath(path, Paint()..color = color);
    switch (brand) {
      case SignInBrand.whatsapp:
        fill(whatsappMark, OrdoColors.whatsapp);
      case SignInBrand.telegram:
        canvas.drawCircle(
          const Offset(12, 12),
          12,
          Paint()..color = OrdoColors.brandTelegram,
        );
        fill(telegramPlane, OrdoColors.surface);
      case SignInBrand.google:
        fill(googleRed, OrdoColors.brandGoogleRed);
        fill(googleBlue, OrdoColors.brandGoogleBlue);
        fill(googleYellow, OrdoColors.brandGoogleYellow);
        fill(googleGreen, OrdoColors.brandGoogleGreen);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SignInMarkPainter old) => old.brand != brand;
}
