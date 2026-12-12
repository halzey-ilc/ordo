import 'dart:math';

import 'package:flutter/services.dart';
import 'package:ordo/features/photos/domain/device_gallery.dart';
import 'package:photo_manager/photo_manager.dart';

/// Галерея через `photo_manager`: система отдаёт уменьшенные копии, а не
/// целые файлы, поэтому сетка не забивает память дешёвого телефона.
final class PhotoManagerGallery implements DeviceGallery {
  new();

  static const _longSide = 1280;

  static const _permission = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: false,
    ),
  );

  final _albums = <String, AssetPathEntity>{};

  @override
  Future<bool> open() async {
    try {
      final state = await PhotoManager.requestPermissionExtend(
        requestOption: _permission,
      );
      return state.hasAccess;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      // Веб и тесты: галереи нет, остаются камера и файлы.
      return false;
    }
  }

  @override
  Future<void> openSettings() => PhotoManager.openSetting();

  @override
  Future<List<GalleryAlbum>> albums() async {
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      filterOption: FilterOptionGroup(orders: [const OrderOption()]),
    );
    final result = <GalleryAlbum>[];
    for (final path in paths) {
      final count = await path.assetCountAsync;
      if (count == 0) continue;
      _albums[path.id] = path;
      result.add((
        id: path.id,
        name: path.isAll ? '' : path.name,
        count: count,
      ));
    }
    final all = paths.where((p) => p.isAll).firstOrNull?.id;
    return result..sort((a, b) => a.id == all ? -1 : (b.id == all ? 1 : 0));
  }

  @override
  Future<List<GalleryPhoto>> photos(String albumId, int from, int to) async {
    final assets =
        await _albums[albumId]?.getAssetListRange(start: from, end: to) ??
        const <AssetEntity>[];
    return [
      for (final a in assets)
        (id: a.id, width: a.orientatedWidth, height: a.orientatedHeight),
    ];
  }

  AssetEntity _asset(GalleryPhoto photo) => AssetEntity(
    id: photo.id,
    typeInt: AssetType.image.index,
    width: photo.width,
    height: photo.height,
  );

  @override
  Future<Uint8List?> thumbnail(GalleryPhoto photo) =>
      _read(photo, const ThumbnailSize.square(300), quality: 80);

  @override
  Future<Uint8List?> forSending(GalleryPhoto photo) {
    final long = max(photo.width, photo.height);
    final scale = long > _longSide ? _longSide / long : 1.0;
    return _read(
      photo,
      long == 0
          ? const ThumbnailSize.square(_longSide)
          : ThumbnailSize(
              (photo.width * scale).round(),
              (photo.height * scale).round(),
            ),
      quality: 82,
    );
  }

  /// Снимок могли удалить, пока шторка открыта.
  Future<Uint8List?> _read(
    GalleryPhoto photo,
    ThumbnailSize size, {
    required int quality,
  }) async {
    try {
      return await _asset(photo).thumbnailDataWithSize(size, quality: quality);
    } on PlatformException {
      return null;
    }
  }
}
