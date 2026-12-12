import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/icons.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Пространство Ordo: магазин (CRM), Market для покупок, Торг.
enum OrdoSpace { shop, market, torg }

/// Капсула слева вверху во всех трёх продуктах: «куда я». Один тап —
/// шторка с выбором, второй — вы в другом продукте.
class OrdoSpaceSwitcher extends StatelessWidget {
  const new({
    required this.space,
    required this.label,
    required this.onPressed,
    this.dark = false,
    super.key,
  });

  final OrdoSpace space;

  /// Название магазина или продукта.
  final String label;

  final VoidCallback onPressed;

  /// На тёмном экране Торга.
  final bool dark;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    child: Container(
      height: 44,
      constraints: const BoxConstraints(maxWidth: 270),
      padding: const EdgeInsets.only(left: 6, right: OrdoSpacing.md),
      decoration: BoxDecoration(
        color: dark ? OrdoColors.torgSurface : OrdoColors.surface,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OrdoSpaceLogo(space),
          const SizedBox(width: OrdoSpacing.sm),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrdoTypography.label.copyWith(
                color: dark ? OrdoColors.torgText : OrdoColors.graphite,
              ),
            ),
          ),
          const SizedBox(width: OrdoSpacing.xs),
          CustomPaint(
            size: const Size(12, 12),
            painter: _ChevronDown(dark ? OrdoColors.torgDim : OrdoColors.muted),
          ),
        ],
      ),
    ),
  );
}

/// Квадратный значок пространства: бирюза — магазин, шафран — Market,
/// табло — Торг.
class OrdoSpaceLogo extends StatelessWidget {
  const new(this.space, {this.size = 32, super.key});

  final OrdoSpace space;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (space) {
      OrdoSpace.shop => (
        OrdoColors.primary,
        OrdoColors.onGraphite,
        OrdoIcons.storefrontOutlined,
      ),
      OrdoSpace.market => (
        OrdoColors.accent,
        OrdoColors.graphite,
        OrdoIcons.shoppingBagOutlined,
      ),
      OrdoSpace.torg => (
        OrdoColors.torgBackground,
        OrdoColors.torgSignal,
        OrdoIcons.showChart,
      ),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.31),
      ),
      child: Icon(icon, size: size * 0.56, color: foreground),
    );
  }
}

class _ChevronDown extends CustomPainter {
  new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.29, w * 0.42)
        ..lineTo(w * 0.5, w * 0.63)
        ..lineTo(w * 0.71, w * 0.42),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronDown oldDelegate) => oldDelegate.color != color;
}
