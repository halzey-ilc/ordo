import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';

/// Цвет корпуса рисованного телефона.
enum PhoneFinish {
  black([Color(0xFF5A6764), Color(0xFF252D2B), Color(0xFF101413)]),
  white([Color(0xFFFFFFFF), Color(0xFFECEAE4), Color(0xFFCFCCC3)]),
  blue([Color(0xFFDCE8F3), Color(0xFFBFD3E6), Color(0xFF93B0CB)]),
  pink([Color(0xFFFBE8EA), Color(0xFFF1D3D6), Color(0xFFD9AEB4)]),
  green([Color(0xFFDDE9DC), Color(0xFFB7CDB7), Color(0xFF86A388)]),
  gold([Color(0xFFF7EBD3), Color(0xFFE6D2A8), Color(0xFFC2A66F)]),
  violet([Color(0xFFE9E2F3), Color(0xFFCFC2E2), Color(0xFFA392BF)]),
  gray([Color(0xFFD6D5D0), Color(0xFFA9A7A0), Color(0xFF77756E)]);

  new(this.colors);

  /// От света к тени.
  final List<Color> colors;

  static const Map<PhoneFinish, List<String>> _words = {
    black: ['чёрн', 'черн', 'black', 'graphite', 'графит', 'midnight', 'тёмн'],
    white: ['бел', 'white', 'starlight', 'silver', 'серебр'],
    blue: ['син', 'голуб', 'blue'],
    pink: ['роз', 'pink', 'rose', 'красн', 'red'],
    green: ['зел', 'green', 'мят', 'mint'],
    gold: ['зол', 'gold', 'жёлт', 'желт', 'yellow', 'desert'],
    violet: ['фиол', 'purple', 'violet', 'сирен', 'лаванд'],
    gray: ['сер', 'gray', 'grey', 'титан', 'titan', 'natural'],
  };

  /// Цвет из названия варианта: «128 ГБ, чёрный». `null` — не назван.
  static PhoneFinish? fromName(String name) {
    final text = name.toLowerCase();
    for (final MapEntry(:key, :value) in _words.entries) {
      if (value.any(text.contains)) return key;
    }
    return null;
  }
}

/// Рисованный телефон вместо фото, которого магазин не добавил. Это образ
/// «какой-то телефон такого цвета», а не снимок модели.
class PhoneArt extends StatelessWidget {
  const new({
    required this.height,
    this.finish = PhoneFinish.black,
    this.front = false,
    super.key,
  });

  /// По названию товара: цвет, если он назван, иначе чёрный.
  new named(String name, {required this.height, super.key})
    : finish = PhoneFinish.fromName(name) ?? PhoneFinish.black,
      front = false;

  final double height;
  final PhoneFinish finish;

  /// Экраном вперёд.
  final bool front;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(height * 140 / 285, height),
      painter: _PhonePainter(finish: finish, front: front),
    ),
  );
}

class _PhonePainter extends CustomPainter {
  const new({required this.finish, required this.front});

  final PhoneFinish finish;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 140, size.height / 285);
    paintPhoneFace(canvas, finish: finish, front: front);
  }

  @override
  bool shouldRepaint(_PhonePainter old) =>
      old.finish != finish || old.front != front;
}

const _edge = Color(0xFF8A9793);
const _lensRing = Color(0xFF6E7C78);
const _glass = Color(0xFF0A0E0D);

/// Чертёж из макета: корпус 140 на 285, всё остальное в его масштабе.
void paintPhoneFace(
  Canvas canvas, {
  required PhoneFinish finish,
  required bool front,
}) {
  const body = Rect.fromLTWH(0, 0, 140, 285);
  final shape = RRect.fromRectAndRadius(body, const Radius.circular(28));
  canvas
    ..drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: front ? const [_glass, _glass] : finish.colors,
        ).createShader(body),
    )
    ..drawRRect(
      shape.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _edge,
    );
  front ? _screen(canvas) : _camera(canvas);
}

void _screen(Canvas canvas) {
  const screen = Rect.fromLTWH(7, 7, 126, 271);
  canvas
    ..drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(22)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [OrdoColors.primary, OrdoColors.accentBottom],
        ).createShader(screen),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(51, 16, 38, 11),
        const Radius.circular(6),
      ),
      Paint()..color = _glass,
    );
}

void _camera(Canvas canvas) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(12, 12, 62, 62),
      const Radius.circular(18),
    ),
    Paint()..color = const Color(0xFF1A211F),
  );
  for (final c in const [Offset(31, 31), Offset(55, 55)]) {
    canvas
      ..drawCircle(c, 13, Paint()..color = _lensRing)
      ..drawCircle(c, 11.6, Paint()..color = _glass)
      ..drawCircle(c, 6.5, Paint()..color = const Color(0xFF1B2B38))
      ..drawCircle(
        c.translate(-2.6, -2.6),
        1.8,
        Paint()..color = const Color(0xFF8FB0C4),
      );
  }
}
