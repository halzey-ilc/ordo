import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/data/photo_providers.dart';
import 'package:ordo/features/photos/data/photo_store.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Фото товара или заглушка. Картинка декодируется сразу в размер на
/// экране (cacheWidth): фото 1280 px в строке списка 48 px не держит в
/// памяти лишние мегабайты и не тормозит прокрутку.
class ProductPhoto extends ConsumerStatefulWidget {
  const new({
    required this.path,
    this.size = 48,
    this.radius = OrdoRadii.md,
    this.placeholder,
    super.key,
  });

  final String? path;
  final double size;
  final double radius;

  /// Что показать, пока фото нет. По умолчанию — значок коробки.
  final Widget? placeholder;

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
    final placeholder = Center(
      child:
          widget.placeholder ??
          Icon(
            OrdoIcons.inventory2Outlined,
            size: widget.size * 0.45,
            color: OrdoColors.muted,
          ),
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

/// Закрытые хранилища, откуда показываем снимки.
enum PhotoShelf {
  chat,
  unit;

  PhotoStore store(WidgetRef ref) => switch (this) {
    chat => ref.read(chatPhotoStoreProvider),
    unit => ref.read(unitPhotoStoreProvider),
  };
}

/// Фото из переписки или карточки телефона во всю ширину места.
/// Касание — на весь экран.
/// Пока файл у собеседника не ушёл с телефона, на его месте заглушка;
/// экран пробует скачать ещё раз сам.
class StoredPhoto extends ConsumerStatefulWidget {
  const new({
    required this.path,
    this.shelf = PhotoShelf.chat,
    this.height = 200,
    super.key,
  });

  final String path;
  final PhotoShelf shelf;
  final double height;

  @override
  ConsumerState<StoredPhoto> createState() => _StoredPhotoState();
}

class _StoredPhotoState extends ConsumerState<StoredPhoto> {
  File? _file;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final file = await widget.shelf.store(ref).file(widget.path);
    if (!mounted) return;
    if (file == null) {
      _retry = Timer(const Duration(seconds: 15), () => unawaited(_load()));
    } else {
      setState(() => _file = file);
    }
  }

  Future<void> _open(File file) => showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (context) => GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: ColoredBox(
        color: OrdoColors.night,
        child: InteractiveViewer(child: Center(child: Image.file(file))),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final file = _file;
    final width = MediaQuery.sizeOf(context).width;
    final px = (width * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: file == null
          ? const ColoredBox(
              color: OrdoColors.surfaceSunken,
              child: Icon(OrdoIcons.imageOutlined, color: OrdoColors.muted),
            )
          : GestureDetector(
              onTap: () => _open(file),
              child: Image.file(file, fit: BoxFit.cover, cacheWidth: px),
            ),
    );
  }
}

/// Камера или галерея. `null` — отмена.
Future<ImageSource?> pickPhotoSource(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showOrdoSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(OrdoIcons.photoCameraOutlined),
            title: Text(l10n.photoCamera),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(OrdoIcons.photoLibraryOutlined),
            title: Text(l10n.photoGallery),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
}

/// Снять или выбрать фото, сжать до 1280 px. `null` — отмена.
Future<List<int>?> pickPhotoBytes(BuildContext context) async {
  final source = await pickPhotoSource(context);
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
