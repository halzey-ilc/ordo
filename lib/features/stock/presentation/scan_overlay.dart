import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что читает камера: штрихкоды или напечатанные цифры IMEI.
enum ScanSource { codes, digits }

/// Управление поверх камеры: снизу подсказка и «Штрихкод | Цифры»,
/// справа фонарик. Больше на камере ничего нет.
class ScanOverlay extends StatelessWidget {
  const new({
    required this.source,
    required this.onSource,
    required this.torch,
    required this.onTorch,
    required this.hint,
    this.attention = false,
    this.onCollapse,
    super.key,
  });

  /// Сколько места снизу занимают подсказка и кнопки.
  static const double height = 76;

  final ScanSource source;
  final ValueChanged<ScanSource> onSource;
  final bool torch;
  final VoidCallback? onTorch;
  final String hint;

  /// Подсказка важная: штрихкод давно не находится.
  final bool attention;
  final VoidCallback? onCollapse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.md,
          0,
          OrdoSpacing.md,
          OrdoSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: OrdoMotion.of(context, OrdoMotion.fast),
              child: Text(
                hint,
                key: ValueKey(hint),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: OrdoTypography.footnote.copyWith(
                  color: attention
                      ? OrdoColors.accentTop
                      : OrdoColors.onGraphite,
                  // Тень держит контраст над светлой коробкой.
                  shadows: const [
                    Shadow(color: OrdoColors.night, blurRadius: 8),
                    Shadow(color: OrdoColors.night, blurRadius: 2),
                  ],
                ),
              ),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Row(
              children: [
                if (onCollapse case final collapse?)
                  Pressable(
                    onPressed: collapse,
                    semanticLabel: l10n.scanCollapse,
                    child: const SizedBox.square(
                      dimension: OrdoSizes.compactControl,
                      child: Icon(
                        OrdoIcons.expandLess,
                        size: 22,
                        color: OrdoColors.onGraphite,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: OrdoSizes.compactControl),
                Expanded(
                  child: Center(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: OrdoColors.glassOnDark,
                        borderRadius: OrdoRadii.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (value, label) in [
                            (ScanSource.codes, l10n.scanSourceCodes),
                            (ScanSource.digits, l10n.scanSourceDigits),
                          ])
                            _Source(
                              label: label,
                              selected: value == source,
                              onTap: () => onSource(value),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Pressable(
                  onPressed: onTorch,
                  semanticLabel: l10n.scannerTorch,
                  child: SizedBox.square(
                    dimension: OrdoSizes.compactControl,
                    child: Icon(
                      torch ? OrdoIcons.flashlightOn : OrdoIcons.flashlightOff,
                      size: 20,
                      color: torch
                          ? OrdoColors.accentTop
                          : OrdoColors.onGraphite,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.fast),
        curve: OrdoMotion.curve,
        height: OrdoSizes.compactControl,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? OrdoColors.surface : OrdoColors.transparent,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Text(
          label,
          style: OrdoTypography.label.copyWith(
            color: selected ? OrdoColors.graphite : OrdoColors.onGraphite,
          ),
        ),
      ),
    ),
  );
}

/// Камера недоступна: что случилось, вместо картинки.
class ScanProblem extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(OrdoSpacing.xl),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: OrdoTypography.body.copyWith(color: OrdoColors.onGraphite),
      ),
    ),
  );
}
