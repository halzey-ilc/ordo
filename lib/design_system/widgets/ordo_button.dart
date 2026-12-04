import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Вид кнопки.
enum OrdoButtonVariant {
  /// Главное действие экрана: лимонная заливка, графитовый текст.
  primary,

  /// Второе действие: прозрачная, с графитовой рамкой.
  secondary,

  /// Тёмная: на светлом фоне, когда лимон уже занят другим действием.
  dark,
}

/// Кнопка Ordo с «пружинкой» при нажатии.
class OrdoButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = OrdoButtonVariant.primary,
    this.icon,
    this.expand = true,
    super.key,
  });

  const new secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    super.key,
  }) : variant = OrdoButtonVariant.secondary;

  final String label;

  /// `null` — кнопка неактивна.
  final VoidCallback? onPressed;

  final OrdoButtonVariant variant;

  final IconData? icon;

  /// Растянуть на всю ширину. Для кассы — да: в широкую кнопку проще попасть.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (background, foreground, border) = _colors(enabled);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: OrdoSizes.icon, color: foreground),
          const SizedBox(width: OrdoSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            style: OrdoTypography.label.copyWith(color: foreground),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
    return Pressable(
      onPressed: onPressed,
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.fast),
        curve: OrdoMotion.curve,
        constraints: const BoxConstraints(
          minHeight: OrdoSizes.control,
          minWidth: OrdoSizes.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
        decoration: BoxDecoration(
          color: background,
          borderRadius: OrdoRadii.lgAll,
          border: border == null ? null : Border.all(color: border),
        ),
        child: content,
      ),
    );
  }

  (Color, Color, Color?) _colors(bool enabled) {
    if (!enabled) {
      return (OrdoColors.surfaceSunken, OrdoColors.muted, null);
    }
    return switch (variant) {
      OrdoButtonVariant.primary => (OrdoColors.lime, OrdoColors.graphite, null),
      OrdoButtonVariant.secondary => (
        OrdoColors.transparent,
        OrdoColors.graphite,
        OrdoColors.graphite,
      ),
      OrdoButtonVariant.dark => (
        OrdoColors.graphite,
        OrdoColors.onGraphite,
        null,
      ),
    };
  }
}
