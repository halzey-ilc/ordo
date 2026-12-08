import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Пустое состояние: значок в круге с «рогом», заголовок, объяснение и
/// действие, которое этот экран заполнит. Пустой экран — не тупик.
class OrdoEmptyState extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;

  /// Кнопки под текстом, обычно одна главная и одна тихая.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.xxl,
      vertical: OrdoSpacing.xl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: OrdoColors.primaryContainer,
            borderRadius: OrdoRadii.horn(60),
          ),
          child: Icon(icon, size: 48, color: OrdoColors.primary),
        ),
        const SizedBox(height: OrdoSpacing.xlg),
        Text(title, textAlign: TextAlign.center, style: OrdoTypography.title2),
        if (message != null) ...[
          const SizedBox(height: OrdoSpacing.sm),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
          ),
        ],
        for (final action in actions) ...[
          const SizedBox(height: OrdoSpacing.md),
          action,
        ],
      ],
    ),
  );
}
