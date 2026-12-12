import 'package:flutter/widgets.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Цена в тексте: число крупно, валюта мельче и серым.
///
/// Без анимации, для списков и карточек. Там, где сумма досчитывается,
/// нужен `OrdoAmount`.
class OrdoPrice extends StatelessWidget {
  const new(
    this.money, {
    required this.style,
    this.unitColor = OrdoColors.muted,
    this.unitSize,
    this.showUnit = true,
    this.textAlign,
    super.key,
  });

  final Money money;
  final TextStyle style;
  final Color unitColor;

  /// Размер валюты. `null` — чуть больше половины числа.
  final double? unitSize;

  /// В строках чека валюту не повторяем: она стоит у итога. Диктор её
  /// всё равно произносит.
  final bool showUnit;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final text = money.format();
    final cut = text.lastIndexOf(RegExp(r'\s'));
    final number = cut < 0 ? text : text.substring(0, cut);
    return Text.rich(
      TextSpan(
        text: number,
        children: [
          if (showUnit && cut >= 0)
            TextSpan(
              text: text.substring(cut),
              style: TextStyle(
                fontSize: unitSize ?? (style.fontSize ?? 17) * 0.57,
                fontWeight: OrdoTypography.semibold,
                letterSpacing: 0,
                color: unitColor,
              ),
            ),
        ],
      ),
      semanticsLabel: text,
      maxLines: 1,
      textAlign: textAlign,
      style: style,
    );
  }
}
