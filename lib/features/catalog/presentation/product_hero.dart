import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Тёмная витрина модели, как у карточки телефона: фото или рисунок,
/// сверху «назад» и действия владельца.
class ProductHero extends StatelessWidget {
  const new({
    required this.product,
    this.onPhoto,
    this.onEdit,
    this.onArchive,
    super.key,
  });

  final ProductDetails product;

  /// `null` — сотрудник каталог не меняет.
  final VoidCallback? onPhoto;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;

  static const _height = 190.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = [
      (
        OrdoIcons.photoCameraOutlined,
        product.photoPath == null ? l10n.photoAdd : l10n.photoChange,
        onPhoto,
      ),
      (OrdoIcons.editOutlined, l10n.catalogEdit, onEdit),
      (OrdoIcons.archiveOutlined, l10n.catalogArchive, onArchive),
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          radius: 0.9,
          colors: [OrdoColors.assistantSurface, OrdoColors.graphite],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.lg,
                vertical: OrdoSpacing.xs,
              ),
              child: Row(
                spacing: OrdoSpacing.sm,
                children: [
                  OrdoCircleButton(
                    dark: true,
                    icon: OrdoIcons.chevronLeft,
                    semanticLabel: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  for (final (icon, label, action) in actions)
                    if (action != null)
                      OrdoCircleButton(
                        dark: true,
                        icon: icon,
                        semanticLabel: label,
                        onPressed: action,
                      ),
                ],
              ),
            ),
            SizedBox(
              height: _height,
              child: Center(
                child: switch (product.photoPath) {
                  final path? => ProductPhoto(
                    path: path,
                    size: 170,
                    radius: OrdoRadii.lg,
                  ),
                  null when product.tracking == ProductTracking.serial =>
                    PhoneModel(
                      height: 160,
                      finish:
                          PhoneFinish.fromName(
                            product.variants.firstOrNull?.name ?? '',
                          ) ??
                          PhoneFinish.black,
                    ),
                  null => const Icon(
                    OrdoIcons.inventory2Outlined,
                    size: 88,
                    color: OrdoColors.assistantMint,
                  ),
                },
              ),
            ),
            const SizedBox(height: OrdoSpacing.xlg),
          ],
        ),
      ),
    );
  }
}
