import 'package:flutter/widgets.dart';
import 'package:ordo/core/money/money.dart';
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
    this.countFromZero = true,
    super.key,
  });

  final Money money;
  final OrdoAmountSize size;
  final Color? color;

  /// Досчитывать от нуля при первом показе. В длинных списках лучше `false`:
  /// десятки одновременно бегущих цифр отвлекают.
  final bool countFromZero;

  TextStyle get _style => switch (size) {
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
          builder: (context, value, _) => Text(
            Money(value.round(), money.currency).format(),
            style: style,
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}
