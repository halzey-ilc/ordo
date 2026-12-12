import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/spacing.dart';

/// Главная кнопка внизу экрана: поднимается над клавиатурой.
///
/// Обычный `bottomNavigationBar` остаётся под ней, и человек, набрав
/// название, не видит, чем продолжить.
class OrdoBottomAction extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        child: child,
      ),
    ),
  );
}
