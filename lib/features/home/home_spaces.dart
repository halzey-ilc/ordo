import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Входы в Ordo Market и Ordo Торг прямо с «Сегодня»: за аватаром их
/// не находили.
class HomeSpaces extends StatelessWidget {
  const new({required this.onSpace, super.key});

  /// Ordo Market (`false`) или Ordo Торг (`true`).
  final ValueChanged<bool> onSpace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _SpaceTile(
                title: l10n.spaceMarket,
                hint: l10n.homeMarketHint,
                titleColor: OrdoColors.onGraphite,
                decoration: const BoxDecoration(
                  gradient: OrdoGradients.primary,
                  borderRadius: OrdoRadii.lgAll,
                ),
                onPressed: () => onSpace(false),
              ),
            ),
            const SizedBox(width: OrdoSpacing.sm),
            Expanded(
              child: _SpaceTile(
                title: l10n.spaceTorg,
                hint: l10n.homeTorgHint,
                titleColor: OrdoColors.torgSignal,
                decoration: BoxDecoration(
                  color: OrdoColors.torgBackground,
                  borderRadius: OrdoRadii.lgAll,
                  border: Border.all(
                    color: OrdoColors.torgSignal.withValues(alpha: 0.35),
                  ),
                ),
                onPressed: () => onSpace(true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpaceTile extends StatelessWidget {
  const new({
    required this.title,
    required this.hint,
    required this.titleColor,
    required this.decoration,
    required this.onPressed,
  });

  final String title;
  final String hint;
  final Color titleColor;
  final BoxDecoration decoration;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    child: Container(
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      decoration: decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: OrdoTypography.head.copyWith(color: titleColor)),
          const SizedBox(height: OrdoSpacing.xs),
          Text(
            hint,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.torgText),
          ),
        ],
      ),
    ),
  );
}
