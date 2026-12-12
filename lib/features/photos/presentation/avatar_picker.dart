import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/presentation/person_avatar.dart';

/// Большой аватар, который можно сменить: фото или значок камеры и подпись.
class AvatarPicker extends StatelessWidget {
  const new({
    required this.name,
    required this.path,
    required this.label,
    required this.onTap,
    this.bytes,
    super.key,
  });

  static const _size = 112.0;

  final String name;
  final String? path;

  /// Только что выбранное фото, ещё не сохранённое.
  final Uint8List? bytes;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bytes = this.bytes;
    final blank = bytes == null && path == null && name.isEmpty;
    return Pressable(
      semanticLabel: label,
      onPressed: onTap,
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox.square(
              dimension: _size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSwitcher(
                    duration: OrdoMotion.of(context, OrdoMotion.base),
                    child: blank
                        ? Container(
                            key: const ValueKey('blank'),
                            width: _size,
                            height: _size,
                            decoration: const BoxDecoration(
                              color: OrdoColors.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              OrdoIcons.photoCameraOutlined,
                              size: 36,
                              color: OrdoColors.primary,
                            ),
                          )
                        : bytes != null
                        ? OrdoAvatar(
                            name,
                            key: ValueKey(identityHashCode(bytes)),
                            size: _size,
                            colorful: true,
                            image: MemoryImage(bytes),
                          )
                        : PersonAvatar(
                            name,
                            key: ValueKey(path),
                            path: path,
                            size: _size,
                          ),
                  ),
                  if (!blank)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: OrdoColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: OrdoColors.background,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          OrdoIcons.photoCameraOutlined,
                          size: 18,
                          color: OrdoColors.onGraphite,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            Text(
              label,
              style: OrdoTypography.label.copyWith(color: OrdoColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
