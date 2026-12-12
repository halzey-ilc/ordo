import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/gradients.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Плита-герой: выручка за день, итог смены. Одна на экран.
///
/// Задаёт светлый цвет текста по умолчанию для всего содержимого, чтобы
/// вложенный [Text] без стиля не оказался белым на белом.
class OrdoSummaryCard extends StatelessWidget {
  const new({required this.child, this.title, this.trailing, super.key});

  final Widget child;

  /// Подпись сверху, например «Сегодня».
  final String? title;

  /// Элемент справа от подписи: чип, значок.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: OrdoGradients.primary,
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xlg),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: OrdoColors.onGraphite),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null || trailing != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: OrdoSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title ?? '',
                          style: OrdoTypography.bodySmall.copyWith(
                            color: OrdoColors.onPrimaryMuted,
                          ),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
