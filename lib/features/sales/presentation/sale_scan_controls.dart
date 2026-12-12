import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/presentation/sale_scan_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Верх сканера: закрыть и «Продажа | Приход». Справа место фонарика.
class ScanHeader extends StatelessWidget {
  const new({required this.onClose, this.onReceipt, super.key});

  final VoidCallback onClose;
  final VoidCallback? onReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget tab(String label, {required bool on, VoidCallback? onTap}) =>
        Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              height: OrdoSizes.controlSmall,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              decoration: BoxDecoration(
                color: on ? OrdoColors.glassOnDark : null,
                borderRadius: OrdoRadii.pillAll,
              ),
              child: Text(
                label,
                style: OrdoTypography.label.copyWith(
                  color: on ? OrdoColors.onGraphite : OrdoColors.mutedOnDark,
                ),
              ),
            ),
          ),
        );
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.lg,
          vertical: OrdoSpacing.sm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OrdoCircleButton(
              dark: true,
              icon: OrdoIcons.close,
              semanticLabel: l10n.commonClose,
              onPressed: onClose,
            ),
            if (onReceipt != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: OrdoColors.glassOnDark,
                  borderRadius: OrdoRadii.pillAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    tab(l10n.scanSale, on: true),
                    tab(l10n.scanReceipt, on: false, onTap: onReceipt),
                  ],
                ),
              ),
            const SizedBox(width: OrdoSizes.minTouchTarget),
          ],
        ),
      ),
    );
  }
}

/// Низ сканера: режимы, галерея, чтение IMEI с наклейки и «Чек».
class ScanControls extends StatelessWidget {
  const new({
    required this.mode,
    required this.onMode,
    required this.cartCount,
    required this.onGallery,
    required this.onImei,
    required this.onCart,
    this.solid = false,
    super.key,
  });

  /// Высота без нижнего отступа телефона: столько места под ней держат
  /// экраны «Окно» и «Галерея».
  static const double height = 148;

  /// Тёмная плита со скруглением вместо тени поверх камеры.
  final bool solid;

  final SaleScanMode mode;
  final ValueChanged<SaleScanMode> onMode;
  final int cartCount;
  final VoidCallback onGallery;
  final VoidCallback onImei;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: solid
          ? const BoxDecoration(
              color: OrdoColors.night,
              borderRadius: OrdoRadii.sheetTop,
            )
          : const BoxDecoration(gradient: OrdoGradients.cameraControls),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.xl,
            OrdoSpacing.xs,
            OrdoSpacing.xl,
            OrdoSpacing.lg,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (value, label) in [
                    (SaleScanMode.single, l10n.scanModeSingle),
                    (SaleScanMode.batch, l10n.scanModeBatch),
                    (SaleScanMode.window, l10n.scanModeWindow),
                    (SaleScanMode.gallery, l10n.scanModeGallery),
                  ])
                    _ModeLabel(
                      label: label,
                      selected: mode == value,
                      onTap: () => onMode(value),
                    ),
                ],
              ),
              const SizedBox(height: OrdoSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OrdoCircleButton(
                        dark: true,
                        icon: OrdoIcons.photoLibraryOutlined,
                        semanticLabel: l10n.scanModeGallery,
                        onPressed: onGallery,
                      ),
                    ),
                  ),
                  Pressable(
                    onPressed: onImei,
                    semanticLabel: l10n.scanImeiButton,
                    child: Container(
                      width: 74,
                      height: 74,
                      padding: const EdgeInsets.all(OrdoSpacing.xs),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: OrdoColors.onGraphite,
                          width: 4,
                        ),
                      ),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: OrdoGradients.accent,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _CartButton(count: cartCount, onTap: onCart),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeLabel extends StatelessWidget {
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
      child: SizedBox(
        height: OrdoSizes.minTouchTarget,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                selected ? label.toUpperCase() : label,
                style: OrdoTypography.label.copyWith(
                  fontSize: 14,
                  color: selected
                      ? OrdoColors.accentTop
                      : OrdoColors.mutedOnDark,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? OrdoColors.accentTop
                      : OrdoColors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CartButton extends StatelessWidget {
  const new({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Container(
      height: OrdoSizes.minTouchTarget,
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.glassOnDark,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context).scanCart,
            style: OrdoTypography.label.copyWith(color: OrdoColors.onGraphite),
          ),
          if (count > 0) ...[
            const SizedBox(width: OrdoSpacing.sm),
            OrdoCounter(count, accent: true),
          ],
        ],
      ),
    ),
  );
}
