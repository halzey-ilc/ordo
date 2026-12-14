import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Капсула режима справа сверху: касание переключает.
class AssistantModePill extends StatelessWidget {
  const new({required this.turbo, required this.onPressed, super.key});

  final bool turbo;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = turbo ? l10n.aiModeTurbo : l10n.aiModeNormal;
    return Pressable(
      semanticLabel: l10n.aiModeChange(name),
      onPressed: onPressed,
      child: Container(
        height: OrdoSizes.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        decoration: const BoxDecoration(
          color: OrdoColors.glassOnDark,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: turbo
                      ? OrdoColors.accent
                      : AssistantSkin.of(context).glow,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: OrdoSpacing.sm),
              Text(
                name,
                style: OrdoTypography.label.copyWith(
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

/// Второй шаг знакомства: «Обычный» или «Турбо».
class AssistantModeChoice extends StatelessWidget {
  const new({required this.turbo, required this.onChanged, super.key});

  final bool turbo;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.aiModeTitle,
          textAlign: TextAlign.center,
          style: OrdoTypography.largeTitle.copyWith(
            color: OrdoColors.onGraphite,
            fontSize: 29,
          ),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        Text(
          l10n.aiModeText,
          textAlign: TextAlign.center,
          style: OrdoTypography.callout.copyWith(
            color: AssistantSkin.of(context).muted,
          ),
        ),
        const SizedBox(height: OrdoSpacing.xlg),
        for (final (value, name, text) in [
          (false, l10n.aiModeNormal, l10n.aiModeNormalText),
          (true, l10n.aiModeTurbo, l10n.aiModeTurboText),
        ])
          _Option(
            name: name,
            text: text,
            selected: turbo == value,
            onTap: () => onChanged(value),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const new({
    required this.name,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    selected: selected,
    child: Pressable(
      onPressed: onTap,
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.fast),
        margin: const EdgeInsets.only(bottom: OrdoSpacing.sm),
        padding: const EdgeInsets.all(OrdoSpacing.lg),
        decoration: BoxDecoration(
          color: AssistantSkin.of(context).surface,
          borderRadius: OrdoRadii.lgAll,
          border: Border.all(
            color: selected
                ? AssistantSkin.of(context).glow
                : OrdoColors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: OrdoTypography.head.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  Text(
                    text,
                    style: OrdoTypography.footnote.copyWith(
                      color: AssistantSkin.of(context).muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: OrdoSpacing.md),
            Icon(
              selected ? OrdoIcons.checkCircle : OrdoIcons.circleOutlined,
              color: selected
                  ? AssistantSkin.of(context).glow
                  : AssistantSkin.of(context).muted,
            ),
          ],
        ),
      ),
    ),
  );
}
