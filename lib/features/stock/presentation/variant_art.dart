import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/stock/domain/stock.dart';

/// Картинка товара в строке: фото, рисованный телефон его цвета или сумка
/// у аксессуаров.
class VariantArt extends StatelessWidget {
  const new(this.variant, {this.size = 44, super.key});

  final StockVariant variant;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (variant.photoPath case final path?) {
      return ProductPhoto(path: path, size: size, radius: OrdoRadii.sm);
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: OrdoColors.surfaceSunken,
        borderRadius: OrdoRadii.smAll,
      ),
      child: variant.isSerial
          ? PhoneArt.named(variant.variantName, height: size * 0.8)
          : Icon(
              OrdoIcons.shoppingBagOutlined,
              size: size * 0.5,
              color: OrdoColors.muted,
            ),
    );
  }
}
