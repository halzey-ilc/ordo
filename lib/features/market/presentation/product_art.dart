import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/photos/photos.dart';

/// Значок аксессуара без фото: наушники узнаём по названию, остальное —
/// пакет с покупкой.
IconData accessoryIcon(String name) =>
    RegExp('airpods|buds|наушник|гарнитур', caseSensitive: false).hasMatch(name)
    ? OrdoIcons.headphonesOutlined
    : OrdoIcons.shoppingBagOutlined;

/// Фото товара, рисованный телефон его цвета или значок аксессуара.
class ProductArt extends StatelessWidget {
  const new({
    required this.offer,
    required this.photoPath,
    required this.height,
    this.iconColor = OrdoColors.primarySoft,
    super.key,
  });

  final MarketOffer offer;
  final String? photoPath;
  final double height;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => switch (photoPath) {
    final path? => ProductPhoto(path: path, size: height),
    null when offer.isSerial => PhoneArt.named(
      offer.variantName,
      height: height,
    ),
    null => Icon(
      accessoryIcon(offer.productName),
      size: height * 0.7,
      color: iconColor,
    ),
  };
}
