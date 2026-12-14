import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Тёмное стекло с тонкой золотой кромкой; мягко опускается сверху.
class NoticeGlass extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// Кромка — просвет между двумя скруглениями.
  static const _edge = 1.0;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: OrdoMotion.of(context, OrdoMotion.sheet),
    curve: OrdoMotion.curve,
    builder: (_, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, -OrdoSpacing.xxxl * (1 - t)),
        child: child,
      ),
    ),
    child: RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(_edge),
        decoration: const BoxDecoration(
          color: OrdoColors.torgBackground,
          gradient: OrdoGradients.torgNoticeEdge,
          borderRadius: OrdoRadii.xlAll,
          boxShadow: OrdoShadows.toast,
        ),
        child: Container(
          padding: const EdgeInsets.all(OrdoSpacing.md),
          decoration: BoxDecoration(
            gradient: OrdoGradients.torgNotice,
            borderRadius:
                OrdoRadii.xlAll -
                const BorderRadius.all(Radius.circular(_edge)),
          ),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    ),
  );
}

/// Миниатюра товара на бронзовой подложке.
class NoticeTile extends StatelessWidget {
  const new({required this.name, required this.phone, super.key});

  final String name;

  /// Покупают у нас; иначе покупатель сдаёт свой телефон.
  final bool phone;

  @override
  Widget build(BuildContext context) => Container(
    width: OrdoSizes.minTouchTarget,
    height: OrdoSizes.row,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      gradient: OrdoGradients.torgTile,
      borderRadius: OrdoRadii.mdAll,
    ),
    child: phone
        ? PhoneArt.named(name, height: OrdoSizes.controlSmall)
        : const Icon(OrdoIcons.swapHoriz, color: OrdoColors.torgChampagne),
  );
}

/// «Позже»: маленький крестик с полной зоной нажатия.
class NoticeClose extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    semanticLabel: AppLocalizations.of(context).torgNoticeLater,
    onPressed: onPressed,
    child: const SizedBox.square(
      dimension: OrdoSizes.compactControl,
      child: Align(
        alignment: Alignment.topRight,
        child: Icon(OrdoIcons.close, size: 20, color: OrdoColors.torgDim),
      ),
    ),
  );
}

/// Плоская кнопка уведомления: матовое золото или прозрачное стекло.
class NoticeButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.gold = false,
    this.busy = false,
    super.key,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback onPressed;
  final bool gold;
  final bool busy;

  @override
  Widget build(BuildContext context) => Pressable(
    semanticLabel: semanticLabel ?? label,
    onPressed: busy ? null : onPressed,
    child: AnimatedOpacity(
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      opacity: busy ? 0.5 : 1,
      child: Container(
        height: OrdoSizes.compactControl,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: gold ? null : OrdoColors.glassOnDark,
          gradient: gold ? OrdoGradients.accentSoft : null,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: OrdoTypography.label.copyWith(
              color: gold ? OrdoColors.graphite : OrdoColors.torgText,
            ),
          ),
        ),
      ),
    ),
  );
}
