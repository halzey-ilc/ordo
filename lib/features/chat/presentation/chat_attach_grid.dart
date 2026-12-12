import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Фото в сетке: снимок из галереи или только что снятый.
@immutable
sealed class AttachPhoto {
  const new();
}

final class GalleryShot extends AttachPhoto {
  const new(this.photo);

  final GalleryPhoto photo;

  // Сетка перечитывает альбом: отметка держится за сам снимок.
  @override
  bool operator ==(Object other) =>
      other is GalleryShot && other.photo.id == photo.id;

  @override
  int get hashCode => photo.id.hashCode;
}

final class CameraShot extends AttachPhoto {
  const new(this.bytes);

  final Uint8List bytes;
}

/// Сетка последних фото: первой стоит камера, касание отмечает снимок
/// номером, ещё одно снимает отметку.
class AttachPhotoGrid extends StatelessWidget {
  const new({
    required this.photos,
    required this.picked,
    required this.access,
    required this.onCamera,
    required this.onAccess,
    required this.onToggle,
    required this.onMore,
    this.controller,
    super.key,
  });

  final List<AttachPhoto> photos;

  /// Отмеченные в порядке отправки.
  final List<AttachPhoto> picked;

  /// `null` — ещё спрашиваем, `false` — доступа нет.
  final bool? access;
  final VoidCallback onCamera;
  final VoidCallback onAccess;
  final ValueChanged<AttachPhoto> onToggle;

  /// Долистали до конца загруженного.
  final VoidCallback onMore;
  final ScrollController? controller;

  static const columns = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ask = access == false;
    final before = ask ? 2 : 1;
    return GridView.builder(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.sm),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: OrdoSpacing.xs,
        crossAxisSpacing: OrdoSpacing.xs,
      ),
      itemCount: photos.length + before,
      itemBuilder: (context, i) {
        if (i == 0) {
          return _Source(
            icon: OrdoIcons.photoCameraOutlined,
            label: l10n.chatAttachCamera,
            dark: true,
            onTap: onCamera,
          );
        }
        if (ask && i == 1) {
          return _Source(
            icon: OrdoIcons.photoLibraryOutlined,
            label: l10n.chatAttachAccess,
            onTap: onAccess,
          );
        }
        final index = i - before;
        if (index >= photos.length - 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) => onMore());
        }
        final photo = photos[index];
        return _PhotoTile(
          key: ValueKey(photo),
          photo: photo,
          label: l10n.chatAttachPhoto(index + 1),
          number: picked.indexOf(photo) + 1,
          onTap: () => onToggle(photo),
        );
      },
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const new({
    required this.photo,
    required this.label,
    required this.number,
    required this.onTap,
    super.key,
  });

  final AttachPhoto photo;
  final String label;

  /// Номер в отправке; 0 — не отмечено.
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = number > 0;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Отмеченное фото чуть отступает: выбор видно и без номера.
            AnimatedPadding(
              duration: OrdoMotion.of(context, OrdoMotion.fast),
              curve: OrdoMotion.curve,
              padding: EdgeInsets.all(on ? OrdoSpacing.xs : 0),
              child: ClipRRect(
                borderRadius: OrdoRadii.smAll,
                child: switch (photo) {
                  GalleryShot(:final photo) => _Thumb(photo),
                  CameraShot(:final bytes) => Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    cacheWidth: 360,
                    gaplessPlayback: true,
                  ),
                },
              ),
            ),
            Positioned(
              right: OrdoSpacing.sm,
              top: OrdoSpacing.sm,
              child: AnimatedContainer(
                duration: OrdoMotion.of(context, OrdoMotion.fast),
                curve: OrdoMotion.curve,
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? OrdoColors.primary : OrdoColors.photoCheck,
                  shape: BoxShape.circle,
                  border: Border.all(color: OrdoColors.surface, width: 2),
                ),
                child: on
                    ? Text(
                        '$number',
                        textScaler: TextScaler.noScaling,
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.onGraphite,
                          fontWeight: OrdoTypography.semibold,
                          height: 1,
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Уменьшенная копия: читается, когда плитка попала на экран.
class _Thumb extends ConsumerStatefulWidget {
  const new(this.photo);

  final GalleryPhoto photo;

  @override
  ConsumerState<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends ConsumerState<_Thumb> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final bytes = await ref.read(deviceGalleryProvider).thumbnail(widget.photo);
    if (mounted) setState(() => _bytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return AnimatedSwitcher(
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      child: bytes == null
          ? const ColoredBox(
              color: OrdoColors.surfaceSunken,
              child: SizedBox.expand(),
            )
          : Image.memory(
              bytes,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
            ),
    );
  }
}

class _Source extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.dark = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = dark ? OrdoColors.onGraphite : OrdoColors.primary;
    return Pressable(
      semanticLabel: label,
      onPressed: onTap,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: dark ? OrdoGradients.cameraTile : null,
            color: dark ? null : OrdoColors.primaryContainer,
            borderRadius: OrdoRadii.smAll,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: OrdoTypography.caption.copyWith(
                  color: color,
                  fontWeight: OrdoTypography.semibold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
