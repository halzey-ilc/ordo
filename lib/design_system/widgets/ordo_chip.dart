import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Чип-фильтр: «Все», «Новые», «Б/у». Выбранный — бирюзовый.
class OrdoChip extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.count,
    super.key,
  });

  final String label;
  final bool selected;

  /// Получает новое состояние выбора. `null` — чип неактивен.
  final ValueChanged<bool>? onSelected;

  /// Число рядом с подписью, например количество товаров в фильтре.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? OrdoColors.onGraphite : OrdoColors.primary;
    final countColor = selected ? OrdoColors.onPrimaryMuted : OrdoColors.muted;
    final onSelected = this.onSelected;
    return Semantics(
      selected: selected,
      child: Pressable(
        onPressed: onSelected == null ? null : () => onSelected(!selected),
        // Видимая высота 40, зона нажатия 48.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
          child: AnimatedContainer(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            curve: OrdoMotion.curve,
            height: OrdoSizes.compactControl,
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
            decoration: BoxDecoration(
              color: selected ? OrdoColors.primary : OrdoColors.surface,
              borderRadius: OrdoRadii.pillAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: OrdoTypography.label.copyWith(color: foreground),
                ),
                if (count != null) ...[
                  const SizedBox(width: OrdoSpacing.xs + 2),
                  Text(
                    '$count',
                    style: OrdoTypography.label.copyWith(color: countColor),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
