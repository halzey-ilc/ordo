import 'package:ordo/features/photos/data/photo_manager_gallery.dart';
import 'package:ordo/features/photos/domain/device_gallery.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_gallery_provider.g.dart';

@Riverpod(keepAlive: true)
DeviceGallery deviceGallery(Ref ref) => PhotoManagerGallery();
