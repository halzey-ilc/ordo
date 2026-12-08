import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Один вариант сегментированного переключателя.
class OrdoSegment<T> {
  const new({required this.value, required this.label});

  final T value;
  final String label;
}

/// Сегментированный переключатель со скользящим ползунком:
/// «Сомы | Проценты», «День | Неделя | Месяц».
class OrdoSegmentedControl<T> extends StatelessWidget {
  const new({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(segments.length >= 2, 'Нужно хотя бы два варианта');

  final List<OrdoSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  static const double _inset = OrdoSpacing.xxs;

  @override
  Widget build(BuildContext context) {
    final index = segments.indexWhere((s) => s.value == selected);
    final count = segments.length;
    // Выравнивание от -1 (левый край) до 1 (правый) для ползунка шириной 1/n.
    final x = index < 0 ? -1.0 : -1 + 2 * index / (count - 1);
    final duration = OrdoMotion.of(context, OrdoMotion.base);

    return Container(
      constraints: const BoxConstraints(minHeight: OrdoSizes.compactControl),
      padding: const EdgeInsets.all(_inset),
      decoration: const BoxDecoration(
        color: OrdoColors.surfaceSunken,
        borderRadius: OrdoRadii.smAll,
      ),
      child: Stack(
        children: [
          if (index >= 0)
            Positioned.fill(
              child: AnimatedAlign(
                alignment: Alignment(x, 0),
                duration: duration,
                curve: OrdoMotion.curve,
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: OrdoColors.surface,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                      boxShadow: OrdoShadows.thumb,
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final segment in segments)
                Expanded(
                  child: _SegmentLabel(
                    label: segment.label,
                    selected: segment.value == selected,
                    onTap: () => onChanged(segment.value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: OrdoSizes.compactControl,
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: OrdoMotion.of(context, OrdoMotion.fast),
              curve: OrdoMotion.curve,
              style: OrdoTypography.label.copyWith(
                color: selected ? OrdoColors.graphite : OrdoColors.muted,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ),
      ),
    );
  }
}
