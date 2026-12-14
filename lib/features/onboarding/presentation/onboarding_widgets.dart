import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Верх шага: «Назад» слева, «Шаг 1 из 2» справа и полоска прогресса.
class OnboardingStepHeader extends StatelessWidget {
  const new({required this.step, required this.total, this.onBack, super.key});

  /// Номер шага с единицы.
  final int step;
  final int total;

  /// `null` — назад некуда, кнопки нет.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onBack = this.onBack;
    return Column(
      children: [
        SizedBox(
          height: OrdoSizes.minTouchTarget,
          child: Row(
            children: [
              if (onBack != null)
                TextButton.icon(
                  onPressed: onBack,
                  icon: const Icon(OrdoIcons.chevronLeft, size: OrdoSizes.icon),
                  label: Text(l10n.onboardingBack),
                ),
              const Spacer(),
              Text(
                l10n.onboardingStepOf(step, total),
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                if (i > 1) const SizedBox(width: OrdoSpacing.xs + 2),
                Expanded(
                  child: AnimatedContainer(
                    duration: OrdoMotion.of(context, OrdoMotion.base),
                    curve: OrdoMotion.curve,
                    height: OrdoSpacing.xs,
                    decoration: BoxDecoration(
                      color: i <= step ? OrdoColors.primary : OrdoColors.border,
                      borderRadius: OrdoRadii.pillAll,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Карточка ниши (F-01b): значок, название, пояснение и отметка выбора
/// или значок «Скоро».
class NicheCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.available,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: available,
      button: true,
      child: Pressable(
        onPressed: available ? onTap : null,
        child: AnimatedContainer(
          duration: OrdoMotion.of(context, OrdoMotion.fast),
          curve: OrdoMotion.curve,
          padding: const EdgeInsets.all(OrdoSpacing.lg),
          decoration: BoxDecoration(
            color: OrdoColors.surface,
            borderRadius: OrdoRadii.lgAll,
            border: Border.all(
              color: selected ? OrdoColors.primary : OrdoColors.surface,
              width: OrdoSizes.focusBorderWidth,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: OrdoSpacing.xxxl,
                height: OrdoSpacing.xxxl,
                decoration: BoxDecoration(
                  color: selected
                      ? OrdoColors.primary
                      : OrdoColors.surfaceSunken,
                  borderRadius: OrdoRadii.mdAll,
                ),
                child: Icon(
                  icon,
                  size: OrdoSizes.icon,
                  color: selected ? OrdoColors.onGraphite : OrdoColors.primary,
                ),
              ),
              const SizedBox(width: OrdoSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: OrdoTypography.head),
                    Text(
                      subtitle,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: OrdoSpacing.sm),
              if (!available)
                OrdoBadge(l10n.onboardingNicheSoon, tone: OrdoBadgeTone.offline)
              else if (selected)
                Container(
                  width: OrdoSpacing.xl + 2,
                  height: OrdoSpacing.xl + 2,
                  decoration: const BoxDecoration(
                    color: OrdoColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    OrdoIcons.check,
                    size: OrdoSpacing.lg,
                    color: OrdoColors.onGraphite,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Каркас шага: прокручиваемое содержимое и кнопки, прижатые к низу.
class OnboardingStepLayout extends StatelessWidget {
  const new({required this.content, required this.bottom, super.key});

  final List<Widget> content;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          children: content,
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          OrdoSpacing.sm,
          OrdoSpacing.screen,
          OrdoSpacing.lg,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: bottom),
      ),
    ],
  );
}
