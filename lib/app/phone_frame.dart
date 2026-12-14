import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';

/// Веб-версия на компьютере: приложение остаётся шириной с телефон, а не
/// растягивается на весь монитор. На телефоне рамки не видно.
class PhoneFrame extends StatelessWidget {
  const new({required this.child, super.key});

  static const double _width = 480;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= _width) return child;
    return ColoredBox(
      color: OrdoColors.night,
      child: Center(
        child: SizedBox(
          width: _width,
          child: ClipRect(
            child: MediaQuery(
              // Экраны считают размеры от ширины окна: даём им свою.
              data: media.copyWith(size: Size(_width, media.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
