import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/data/photo_providers.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Фото товара или заглушка. Картинка декодируется сразу в размер на
/// экране (cacheWidth): фото 1280 px в строке списка 48 px не держит в
/// памяти лишние мегабайты и не тормозит прокрутку.
class ProductPhoto extends ConsumerStatefulWidget {
  const new({
    required this.path,
    this.size = 48,
    this.radius = OrdoRadii.md,
    super.key,
  });

  final String? path;
  final double size;
  final double radius;

  @override
  ConsumerState<ProductPhoto> createState() => _ProductPhotoState();
}

class _ProductPhotoState extends ConsumerState<ProductPhoto> {
  Future<File?>? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ProductPhoto old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _load();
  }

  void _load() {
    final path = widget.path;
    _file = path == null ? null : ref.read(photoStoreProvider).file(path);
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.inventory_2_outlined,
      size: widget.size * 0.45,
      color: OrdoColors.muted,
    );
    final px = (widget.size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: ColoredBox(
        color: OrdoColors.surfaceSunken,
        child: SizedBox.square(
          dimension: widget.size,
          child: _file == null
              ? placeholder
              : FutureBuilder<File?>(
                  future: _file,
                  builder: (context, snap) => switch (snap.data) {
                    final file? => Image.file(
                      file,
                      fit: BoxFit.cover,
                      cacheWidth: px,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
                    null => placeholder,
                  },
                ),
        ),
      ),
    );
  }
}

/// Снять или выбрать фото, сжать до 1280 px. `null` — отмена.
Future<List<int>?> pickPhotoBytes(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoCamera),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoGallery),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  final picked = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1280,
    maxHeight: 1280,
    imageQuality: 80,
    requestFullMetadata: false,
  );
  if (picked == null) return null;
  return await picked.readAsBytes();
}
