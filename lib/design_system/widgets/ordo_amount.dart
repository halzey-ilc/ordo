import 'package:flutter/widgets.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Размер суммы.
enum OrdoAmountSize { large, medium, small }

/// Сумма крупным шрифтом с анимацией досчёта.
///
/// При появлении сумма «досчитывается» от нуля, при изменении — от прежнего
/// значения к новому. Экранный диктор слышит только итоговую сумму, без
/// промежуточных чисел. При «уменьшить движение» сумма меняется сразу.
class OrdoAmount extends StatelessWidget {
  const new(
    this.money, {
    this.size = OrdoAmountSize.large,
    this.color,
    this.style,
    this.countFromZero = true,
    this.mutedCurrency = false,
    super.key,
  });

  final Money money;
  final OrdoAmountSize size;
  final Color? color;

  /// Особый размер, например сумма дня. `null` — по [size].
  final TextStyle? style;

  /// Досчитывать от нуля при первом показе. В длинных списках лучше `false`:
  /// десятки одновременно бегущих цифр отвлекают.
  final bool countFromZero;

  /// Валюта мельче и серым: глаз сразу берёт число.
  final bool mutedCurrency;

  Widget _text(String text, TextStyle style) {
    final cut = text.lastIndexOf(RegExp(r'\s'));
    if (!mutedCurrency || cut < 0) {
      return Text(text, style: style, maxLines: 1);
    }
    return Text.rich(
      TextSpan(
        text: text.substring(0, cut + 1),
        children: [
          TextSpan(
            text: text.substring(cut + 1),
            style: OrdoTypography.title2.copyWith(color: OrdoColors.muted),
          ),
        ],
      ),
      style: style,
      maxLines: 1,
    );
  }

  TextStyle get _style =>
      style ??
      switch (size) {
        OrdoAmountSize.large => OrdoTypography.amountLarge,
        OrdoAmountSize.medium => OrdoTypography.amountMedium,
        OrdoAmountSize.small => OrdoTypography.amountSmall,
      };

  @override
  Widget build(BuildContext context) {
    final style = color == null ? _style : _style.copyWith(color: color);
    final target = money.amountMinor.toDouble();
    return Semantics(
      label: money.format(),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          // Ключ по валюте: при смене валюты досчёт между ними не имеет смысла.
          key: ValueKey(money.currency),
          tween: Tween(begin: countFromZero ? 0 : target, end: target),
          duration: OrdoMotion.of(context, OrdoMotion.count),
          curve: OrdoMotion.curve,
          builder: (context, value, _) =>
              _text(Money(value.round(), money.currency).format(), style),
        ),
      ),
    );
  }
}
