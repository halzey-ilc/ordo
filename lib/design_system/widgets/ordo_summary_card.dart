import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Тёмная карточка-сводка: выручка за день, итог смены.
///
/// Задаёт светлый цвет текста по умолчанию для всего содержимого, чтобы
/// вложенный [Text] без стиля не оказался графитом на графите.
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
        color: OrdoColors.graphite,
        borderRadius: OrdoRadii.xlAll,
        boxShadow: OrdoShadows.raised,
      ),
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xl),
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
                            color: OrdoColors.mutedOnDark,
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
