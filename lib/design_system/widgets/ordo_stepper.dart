import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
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
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;

  /// Подсказки кнопок для экранного диктора.
  final String lessLabel;
  final String moreLabel;
  final int min;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final max = this.max;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: lessLabel,
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove, color: OrdoColors.primary),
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
          onPressed: max == null || value < max
              ? () => onChanged(value + 1)
              : null,
          icon: const Icon(Icons.add, color: OrdoColors.primary),
        ),
      ],
    );
  }
}
