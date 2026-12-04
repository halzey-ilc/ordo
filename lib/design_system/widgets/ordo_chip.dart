import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Чип-фильтр: «Все», «Новые», «Б/у». Выбранный — графитовый.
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
    final foreground = selected ? OrdoColors.onGraphite : OrdoColors.graphite;
    final countColor = selected ? OrdoColors.mutedOnDark : OrdoColors.muted;
    final onSelected = this.onSelected;
    return Semantics(
      selected: selected,
      child: Pressable(
        onPressed: onSelected == null ? null : () => onSelected(!selected),
        child: AnimatedContainer(
          duration: OrdoMotion.of(context, OrdoMotion.fast),
          curve: OrdoMotion.curve,
          constraints: const BoxConstraints(
            minHeight: OrdoSizes.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
          decoration: BoxDecoration(
            color: selected ? OrdoColors.graphite : OrdoColors.surface,
            borderRadius: OrdoRadii.pillAll,
            border: Border.all(
              color: selected ? OrdoColors.graphite : OrdoColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: OrdoTypography.label.copyWith(color: foreground),
              ),
              if (count != null) ...[
                const SizedBox(width: OrdoSpacing.xs),
                Text(
                  '$count',
                  style: OrdoTypography.label.copyWith(color: countColor),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
