import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/data/photo_providers.dart';
import 'package:ordo/features/photos/presentation/product_photo.dart';

/// Аватар с фото из хранилища. Пока фото нет или оно качается — инициалы.
class PersonAvatar extends ConsumerStatefulWidget {
  const new(
    this.name, {
    required this.path,
    this.size = 40,
    this.colorful = true,
    this.self = false,
    super.key,
  });

  final String name;
  final String? path;
  final double size;
  final bool colorful;
  final bool self;

  @override
  ConsumerState<PersonAvatar> createState() => _PersonAvatarState();
}

class _PersonAvatarState extends ConsumerState<PersonAvatar> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PersonAvatar old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _load();
  }

  void _load() {
    final path = widget.path;
    if (path == null) {
      _file = null;
      return;
    }
    final store = ref.read(avatarStoreProvider);
    // Уже открывали: рисуем сразу, список не мигает инициалами.
    final ready = store.peek(path);
    if (ready != null) {
      _file = ready;
      return;
    }
    unawaited(
      store.file(path).then((file) {
        if (mounted && widget.path == path) setState(() => _file = file);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    final px = (widget.size * MediaQuery.devicePixelRatioOf(context)).round();
    return OrdoAvatar(
      widget.name,
      size: widget.size,
      colorful: widget.colorful,
      self: widget.self,
      image: file == null
          ? null
          // Снимок 640 px в кружке 52 px не держит лишнюю память.
          : ResizeImage(FileImage(file), width: px),
    );
  }
}

/// Фото человека на весь экран: касание большого аватара в профиле.
class PersonAvatarView extends ConsumerWidget {
  const new({required this.path, super.key});

  final String path;

  /// Открывает фото с мягким появлением.
  static Future<void> open(BuildContext context, String path) =>
      Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          opaque: false,
          barrierColor: OrdoColors.night,
          transitionDuration: OrdoMotion.of(context, OrdoMotion.base),
          reverseTransitionDuration: OrdoMotion.of(context, OrdoMotion.fast),
          pageBuilder: (_, _, _) => PersonAvatarView(path: path),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.read(avatarStoreProvider).peek(path);
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: InteractiveViewer(
        child: Center(
          child: file == null ? const SizedBox.shrink() : Image.file(file),
        ),
      ),
    );
  }
}

/// Снять или выбрать фото для аватара. `null` — отмена. Хватает 640 px:
/// крупнее экрана профиля его нигде не показывают.
Future<Uint8List?> pickAvatarBytes(BuildContext context) async {
  final source = await pickPhotoSource(context);
  if (source == null) return null;
  final picked = await ImagePicker().pickImage(
    source: source,
    maxWidth: 640,
    maxHeight: 640,
    imageQuality: 85,
    preferredCameraDevice: CameraDevice.front,
    requestFullMetadata: false,
  );
  return await picked?.readAsBytes();
}
