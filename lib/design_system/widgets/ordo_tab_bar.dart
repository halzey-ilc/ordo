import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/gradients.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/ordo_badge.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Одна вкладка плавающей панели.
class OrdoTab {
  const new({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge = 0,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  /// Непрочитанное: красный счётчик у значка. 0 — не показывать.
  final int badge;
}

/// Плавающая панель вкладок, главная кнопка приподнята в центре — под
/// большим пальцем любой руки.
///
/// Панель висит над контентом с отступом 16 по бокам. Контенту нужен
/// нижний отступ [OrdoSpacing.tabBarClearance].
class OrdoTabBar extends StatelessWidget {
  const new({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.action,
    this.dark = false,
    this.collapsed,
    super.key,
  });

  /// `true` — панель свёрнута в одну главную кнопку, см. `OrdoBarReveal`.
  final ValueNotifier<bool>? collapsed;

  /// Тёмное табло Ordo Торга: панель не должна светиться на чёрном экране.
  final bool dark;

  final List<OrdoTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  /// Главная кнопка в центре: скан и новая продажа.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final middle = tabs.length ~/ 2;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OrdoSpacing.lg,
        // Место под приподнятую кнопку: иначе её верх не нажимается.
        action == null ? 0 : _lift,
        OrdoSpacing.lg,
        bottom > 0 ? bottom + OrdoSpacing.xs : OrdoSpacing.xlg,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _pill(_tabs(middle)),
          if (action != null) Positioned(top: -_lift, child: action!),
        ],
      ),
    );
  }

  static const double _lift = 10;

  Widget _pill(Widget tabs) {
    final collapsed = this.collapsed;
    if (collapsed == null) {
      return _PillBody(dark: dark, hidden: 0, child: tabs);
    }
    return ValueListenableBuilder(
      valueListenable: collapsed,
      child: tabs,
      builder: (context, hide, child) => TweenAnimationBuilder<double>(
        tween: Tween(end: hide ? 1 : 0),
        duration: OrdoMotion.of(context, OrdoMotion.sheet),
        curve: OrdoMotion.curve,
        child: child,
        builder: (context, t, child) =>
            _PillBody(dark: dark, hidden: t, child: child!),
      ),
    );
  }

  Widget _tabs(int middle) => Row(
    children: [
      for (var i = 0; i < tabs.length; i++) ...[
        if (action != null && i == middle) const SizedBox(width: 74),
        Expanded(
          child: _TabButton(
            tab: tabs[i],
            selected: i == selected,
            dark: dark,
            onTap: () => onSelected(i),
          ),
        ),
      ],
    ],
  );
}

/// Капсула панели. [hidden] от 0 до 1: края съезжаются под главную кнопку.
class _PillBody extends StatelessWidget {
  const new({required this.dark, required this.hidden, required this.child});

  final bool dark;
  final double hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final full = constraints.maxWidth;
      return IgnorePointer(
        ignoring: hidden > 0.5,
        child: Opacity(
          opacity: (1.6 - hidden * 1.6).clamp(0, 1),
          child: Container(
            width: full + (OrdoSizes.tabBar - full) * hidden,
            height: OrdoSizes.tabBar,
            decoration: BoxDecoration(
              color: dark ? OrdoColors.torgSurface : OrdoColors.surface,
              borderRadius: OrdoRadii.pillAll,
              boxShadow: OrdoShadows.raised,
            ),
            clipBehavior: hidden > 0 ? Clip.antiAlias : Clip.none,
            // Вкладки не сжимаются вместе с капсулой, а уходят под край.
            child: OverflowBox(
              minWidth: full,
              maxWidth: full,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.sm),
                child: child,
              ),
            ),
          ),
        ),
      );
    },
  );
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
      (false, false) => OrdoColors.muted,
    };
    return Semantics(
      selected: selected,
      button: true,
      label: tab.badge > 0 ? '${tab.label}, ${tab.badge}' : tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Выбранная вкладка чуть «подпрыгивает».
                AnimatedScale(
                  scale: selected ? 1.12 : 1,
                  duration: OrdoMotion.of(context, OrdoMotion.base),
                  curve: OrdoMotion.curve,
                  child: Icon(
                    selected ? (tab.selectedIcon ?? tab.icon) : tab.icon,
                    size: OrdoSizes.icon,
                    color: color,
                  ),
                ),
                if (tab.badge > 0)
                  Positioned(top: -6, left: 13, child: OrdoCounter(tab.badge)),
              ],
            ),
            const SizedBox(height: OrdoSpacing.xxs),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrdoTypography.caption.copyWith(
                fontSize: 12,
                height: 1.2,
                color: color,
                fontWeight: selected
                    ? OrdoTypography.semibold
                    : OrdoTypography.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Главная круглая кнопка в центре панели: шафран со свечением, 70 × 70.
class OrdoFab extends StatelessWidget {
  const new({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.torg = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  /// Чёрная с янтарём: вход в Торг из Маркета.
  final bool torg;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    child: Container(
      width: OrdoSizes.tabBar,
      height: OrdoSizes.tabBar,
      decoration: BoxDecoration(
        color: torg ? OrdoColors.torgBackground : null,
        gradient: torg ? null : OrdoGradients.accent,
        border: torg
            ? Border.all(color: OrdoColors.torgSignal, width: 1.5)
            : null,
        shape: BoxShape.circle,
        boxShadow: torg ? OrdoShadows.raised : OrdoShadows.accent,
      ),
      child: Icon(
        icon,
        size: 30,
        color: torg ? OrdoColors.torgSignal : OrdoColors.graphite,
      ),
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
      dimension: OrdoSizes.minTouchTarget,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: OrdoSizes.controlSmall,
            height: OrdoSizes.controlSmall,
            decoration: BoxDecoration(
              color: dark ? OrdoColors.glassOnDark : OrdoColors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: OrdoSizes.icon,
              color: dark ? OrdoColors.onGraphite : OrdoColors.primary,
            ),
          ),
          if (badge != null) Positioned(top: -1, right: -1, child: badge!),
        ],
      ),
    ),
  );
}
