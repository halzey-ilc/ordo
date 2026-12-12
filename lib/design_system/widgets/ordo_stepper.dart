import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/icons.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Счётчик «минус · число · плюс» в границах [min]..[max].
class OrdoStepper extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.lessLabel,
    required this.moreLabel,
    this.min = 1,
    this.max,
    this.compact = false,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;

  /// Подсказки кнопок для экранного диктора.
  final String lessLabel;
  final String moreLabel;
  final int min;
  final int? max;

  /// Кружки поменьше внутри строки списка; зона касания та же.
  final bool compact;

  /// Кружок 28, зона касания 44: кнопка прижата к своему краю.
  Widget _small(
    IconData icon,
    String label,
    AlignmentGeometry alignment,
    VoidCallback? onTap,
  ) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    child: Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: OrdoSizes.controlSmall,
          child: Align(
            alignment: alignment,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: OrdoColors.background,
              child: Icon(
                icon,
                size: 16,
                color: onTap == null ? OrdoColors.muted : OrdoColors.primary,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final max = this.max;
    final less = value > min ? () => onChanged(value - 1) : null;
    final more = max == null || value < max ? () => onChanged(value + 1) : null;
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _small(
            OrdoIcons.remove,
            lessLabel,
            AlignmentDirectional.centerStart,
            less,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: OrdoSpacing.sm),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: OrdoTypography.label,
            ),
          ),
          _small(
            OrdoIcons.add,
            moreLabel,
            AlignmentDirectional.centerEnd,
            more,
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: lessLabel,
          onPressed: less,
          icon: const Icon(OrdoIcons.remove, color: OrdoColors.primary),
        ),
        SizedBox(
          width: OrdoSpacing.xxl,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: OrdoTypography.head,
          ),
        ),
        IconButton(
          tooltip: moreLabel,
          onPressed: more,
          icon: const Icon(OrdoIcons.add, color: OrdoColors.primary),
        ),
      ],
    );
  }
}
