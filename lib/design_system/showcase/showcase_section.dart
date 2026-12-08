import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Раздел витрины: заголовок и примеры с одинаковым отступом.
class ShowcaseSection extends StatelessWidget {
  const new({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: OrdoTypography.headline),
          for (final child in children) ...[
            const SizedBox(height: OrdoSpacing.md),
            child,
          ],
        ],
      ),
    );
  }
}

/// Палитра: образец каждого токена цвета с его HEX-кодом.
class ColorSwatches extends StatelessWidget {
  const new({super.key});

  static const List<Color> _colors = [
    OrdoColors.background,
    OrdoColors.surface,
    OrdoColors.surfaceSunken,
    OrdoColors.graphite,
    OrdoColors.graphiteRaised,
    OrdoColors.accent,
    OrdoColors.muted,
    OrdoColors.mutedOnDark,
    OrdoColors.border,
    OrdoColors.success,
    OrdoColors.warning,
    OrdoColors.danger,
    OrdoColors.info,
  ];

  static const double _swatchSize = 56;

  static String _hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: OrdoSpacing.md,
      runSpacing: OrdoSpacing.md,
      children: [
        for (final color in _colors)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _swatchSize,
                height: _swatchSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: OrdoRadii.mdAll,
                  border: Border.all(color: OrdoColors.border),
                ),
              ),
              const SizedBox(height: OrdoSpacing.xs),
              Text(_hex(color), style: OrdoTypography.caption),
            ],
          ),
      ],
    );
  }
}
