import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Одна вкладка плавающей панели.
class OrdoTab {
  const new({required this.icon, required this.label, this.selectedIcon});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// Плавающая панель вкладок и главная кнопка рядом с ней.
///
/// Панель-капсула висит над контентом с отступом 16 по бокам и 28 снизу,
/// главная кнопка — шафрановая, с «рогом». Контенту нужен нижний отступ
/// [OrdoSpacing.tabBarClearance].
class OrdoTabBar extends StatelessWidget {
  const new({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.action,
    this.dark = false,
    super.key,
  });

  /// Тёмное табло Ordo Торга: панель не должна светиться на чёрном экране.
  final bool dark;

  final List<OrdoTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  /// Главная кнопка справа: новая продажа.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OrdoSpacing.lg,
        0,
        OrdoSpacing.lg,
        bottom > 0 ? bottom + OrdoSpacing.xs : OrdoSpacing.xlg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: OrdoSizes.tabBar,
              decoration: const BoxDecoration(
                borderRadius: OrdoRadii.pillAll,
                boxShadow: OrdoShadows.raised,
              ),
              child: ClipRRect(
                borderRadius: OrdoRadii.pillAll,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    color: (dark ? OrdoColors.torgSurface : OrdoColors.surface)
                        .withValues(alpha: 0.94),
                    padding: const EdgeInsets.all(OrdoSpacing.xs),
                    child: Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++)
                          Expanded(
                            child: _TabButton(
                              tab: tabs[i],
                              selected: i == selected,
                              dark: dark,
                              onTap: () => onSelected(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (action != null) ...[const SizedBox(width: 10), action!],
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const new({
    required this.tab,
    required this.selected,
    required this.dark,
    required this.onTap,
  });

  final OrdoTab tab;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch ((dark, selected)) {
      (true, true) => OrdoColors.torgSignal,
      (true, false) => OrdoColors.torgDim,
      (false, true) => OrdoColors.primary,
      (false, false) => OrdoColors.graphite,
    };
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: OrdoMotion.of(context, OrdoMotion.fast),
          curve: OrdoMotion.curve,
          decoration: BoxDecoration(
            color: !selected
                ? OrdoColors.transparent
                : dark
                ? OrdoColors.torgSurfaceRaised
                : OrdoColors.primaryContainer,
            borderRadius: OrdoRadii.xlAll,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? (tab.selectedIcon ?? tab.icon) : tab.icon,
                size: OrdoSizes.icon,
                color: color,
              ),
              const SizedBox(height: OrdoSpacing.xxs),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrdoTypography.caption.copyWith(
                  fontSize: 11,
                  height: 1.2,
                  color: color,
                  fontWeight: selected
                      ? OrdoTypography.bold
                      : OrdoTypography.medium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Главная круглая кнопка рядом с панелью: шафран с «рогом», 64 × 64.
class OrdoFab extends StatelessWidget {
  const new({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    child: Container(
      width: OrdoSizes.tabBar,
      height: OrdoSizes.tabBar,
      decoration: BoxDecoration(
        color: OrdoColors.accent,
        borderRadius: OrdoRadii.horn(OrdoSizes.tabBar / 2),
        boxShadow: OrdoShadows.raised,
      ),
      child: Icon(icon, size: 26, color: OrdoColors.graphite),
    ),
  );
}

/// Круглая кнопка в верхней строке: поиск, чат. Со счётчиком в углу.
class OrdoCircleButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.badge,
    this.dark = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  /// Счётчик в углу, например `OrdoCounter`.
  final Widget? badge;

  /// Полупрозрачная на тёмном экране кассы.
  final bool dark;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    child: SizedBox.square(
      dimension: 48,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: dark ? OrdoColors.glassOnDark : OrdoColors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 22,
              color: dark ? OrdoColors.onGraphite : OrdoColors.primary,
            ),
          ),
          if (badge != null) Positioned(top: -1, right: -1, child: badge!),
        ],
      ),
    ),
  );
}
