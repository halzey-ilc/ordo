import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/ordo_group.dart';
import 'package:ordo/design_system/widgets/ordo_sheet.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Действие плиткой под шапкой карточки: значок и короткая подпись.
/// Несколько таких стоят в ряд поровну.
class OrdoQuickAction extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.danger = false,
    this.brand,
    super.key,
  });

  final IconData icon;
  final String label;

  /// `null` — действие недоступно: плитка бледная.
  final VoidCallback? onPressed;
  final bool danger;

  /// Цвет мессенджера: белый знак на фирменном круге.
  final Color? brand;

  @override
  Widget build(BuildContext context) {
    final color = danger ? OrdoColors.danger : OrdoColors.primary;
    return Pressable(
      onPressed: onPressed,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(
            horizontal: OrdoSpacing.xs,
            vertical: OrdoSpacing.sm,
          ),
          decoration: const BoxDecoration(
            color: OrdoColors.surface,
            borderRadius: OrdoRadii.lgAll,
            boxShadow: OrdoShadows.card,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color:
                      brand ??
                      (danger
                          ? OrdoColors.dangerContainer
                          : OrdoColors.primaryContainer),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: OrdoSizes.icon,
                  color: brand == null ? color : OrdoColors.onGraphite,
                ),
              ),
              const SizedBox(height: OrdoSpacing.sm - 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: OrdoTypography.caption.copyWith(
                    color: danger ? color : OrdoColors.graphite,
                    fontWeight: OrdoTypography.semibold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Плитки [OrdoQuickAction] в ряд одинаковой ширины.
class OrdoQuickActions extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
    child: Row(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(width: OrdoSpacing.sm),
          Expanded(child: child),
        ],
      ],
    ),
  );
}

/// Круглая кнопка в шапке экрана: «+», поиск. Белая, главная — шафран.
class OrdoRoundButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accent = false,
    super.key,
  });

  final IconData icon;

  /// Подпись для экранного диктора.
  final String label;
  final VoidCallback? onPressed;
  final bool accent;

  @override
  Widget build(BuildContext context) => Pressable(
    semanticLabel: label,
    onPressed: onPressed,
    child: Container(
      width: OrdoSizes.controlSmall,
      height: OrdoSizes.controlSmall,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent ? OrdoColors.accent : OrdoColors.surface,
        shape: BoxShape.circle,
        boxShadow: accent ? OrdoShadows.accent : OrdoShadows.card,
      ),
      child: Icon(
        icon,
        size: OrdoSizes.icon,
        color: accent ? OrdoColors.graphite : OrdoColors.primary,
      ),
    ),
  );
}

/// Пункт меню действий.
class OrdoMenuItem<T> {
  const new({
    required this.value,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color = OrdoColors.primary,
    this.danger = false,
  });

  final T value;
  final IconData icon;
  final String title;
  final String? subtitle;

  /// Цвет квадрата со значком.
  final Color color;
  final bool danger;
}

/// Меню действий снизу: то, что раньше занимало ряд кнопок на экране.
/// Возвращает выбранное; `null` — закрыли.
Future<T?> showOrdoMenu<T>(
  BuildContext context, {
  required List<OrdoMenuItem<T>> items,
  String? title,
}) => showOrdoSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xlg,
                0,
                OrdoSpacing.xlg,
                OrdoSpacing.md,
              ),
              child: Text(title, style: OrdoTypography.title2),
            ),
          OrdoGroup(
            children: [
              for (final item in items)
                OrdoRow(
                  leading: OrdoIconTile(
                    item.icon,
                    color: item.danger ? OrdoColors.danger : item.color,
                  ),
                  title: item.title,
                  subtitle: item.subtitle,
                  chevron: false,
                  onTap: () => Navigator.of(context).pop(item.value),
                ),
            ],
          ),
        ],
      ),
    ),
  ),
);

/// Шапка вкладки: крупный заголовок и круглые кнопки справа.
class OrdoTabTitle extends StatelessWidget {
  const new(this.title, {this.actions = const [], super.key});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      OrdoSpacing.screen,
      OrdoSpacing.lg,
      OrdoSpacing.screen,
      OrdoSpacing.md,
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: OrdoTypography.largeTitle),
          ),
        ),
        for (final action in actions) ...[
          const SizedBox(width: OrdoSpacing.sm),
          action,
        ],
      ],
    ),
  );
}
