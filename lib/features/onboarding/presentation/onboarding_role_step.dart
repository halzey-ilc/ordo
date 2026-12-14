import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Развилка: покупать на Маркете или вести магазин. Покупателю экраны
/// магазина закрыты, поэтому выбор сделан двумя разными мирами, а не
/// переключателем.
class OnboardingRoleStep extends StatelessWidget {
  const new({
    required this.onBuyer,
    required this.onShop,
    required this.onJoin,
    super.key,
  });

  final VoidCallback onBuyer;
  final VoidCallback onShop;

  /// По коду приглашения; `null` — входа по коду нет.
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OnboardingStepLayout(
      content: [
        const SizedBox(height: OrdoSpacing.xxl),
        OrdoEntrance(
          child: Text(
            l10n.onboardingRoleTitle,
            style: OrdoTypography.largeTitle,
          ),
        ),
        const SizedBox(height: OrdoSpacing.xl),
        OrdoEntrance(
          order: 1,
          child: _World(
            title: l10n.onboardingRoleBuyer,
            hint: l10n.onboardingRoleBuyerHint,
            gradient: OrdoGradients.marketWorld,
            art: const _MarketArt(),
            onTap: onBuyer,
          ),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoEntrance(
          order: 2,
          child: _World(
            title: l10n.onboardingRoleShop,
            hint: l10n.onboardingRoleShopHint,
            gradient: OrdoGradients.shopWorld,
            art: const _ShopArt(),
            onTap: onShop,
          ),
        ),
        const SizedBox(height: OrdoSpacing.lg),
      ],
      bottom: [
        if (onJoin != null)
          OrdoButton.secondary(label: l10n.onboardingJoin, onPressed: onJoin),
        const SizedBox(height: OrdoSpacing.md),
        Text(
          l10n.onboardingRoleNote,
          textAlign: TextAlign.center,
          style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
        ),
      ],
    );
  }
}

/// Большая карточка: слева куда ведёт, справа рисунок, выходящий за край.
class _World extends StatelessWidget {
  const new({
    required this.title,
    required this.hint,
    required this.gradient,
    required this.art,
    required this.onTap,
  });

  final String title;
  final String hint;
  final Gradient gradient;
  final Widget art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    semanticLabel: '$title. $hint',
    onPressed: onTap,
    child: ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 188),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: OrdoRadii.lgAll,
        ),
        child: Stack(
          children: [
            Positioned(right: 0, top: 0, bottom: 0, width: 150, child: art),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xl,
                OrdoSpacing.xl,
                150,
                OrdoSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: OrdoTypography.title1.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.sm),
                  Text(
                    hint,
                    style: OrdoTypography.subhead.copyWith(
                      color: OrdoColors.onWorld,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Два телефона веером.
class _MarketArt extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        right: 44,
        top: 46,
        child: Transform.rotate(
          angle: -0.22,
          child: const PhoneArt(height: 178, finish: PhoneFinish.blue),
        ),
      ),
      Positioned(
        right: -4,
        top: 26,
        child: Transform.rotate(
          angle: 0.14,
          child: const PhoneArt(height: 194, front: true),
        ),
      ),
    ],
  );
}

/// Столбики продаж: последний — шафрановый, «сегодня».
class _ShopArt extends StatelessWidget {
  const new();

  static const _bars = [0.34, 0.5, 0.42, 0.66, 0.9];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, OrdoSpacing.xxl, OrdoSpacing.lg, 0),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: OrdoMotion.of(context, OrdoMotion.slow) * 2,
      curve: OrdoMotion.curve,
      builder: (context, value, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: OrdoSpacing.xs + 2,
        children: [
          for (final (i, bar) in _bars.indexed)
            Expanded(
              child: FractionallySizedBox(
                alignment: Alignment.bottomCenter,
                heightFactor: bar * value,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == _bars.length - 1
                        ? OrdoColors.accent
                        : OrdoColors.onGraphite.withValues(alpha: 0.24),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(OrdoSpacing.sm),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
