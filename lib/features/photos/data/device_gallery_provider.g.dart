// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_gallery_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceGallery)
final deviceGalleryProvider = DeviceGalleryProvider._();

final class DeviceGalleryProvider
    extends $FunctionalProvider<DeviceGallery, DeviceGallery, DeviceGallery>
    with $Provider<DeviceGallery> {
  DeviceGalleryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceGalleryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceGalleryHash();

  @$internal
  @override
  $ProviderElement<DeviceGallery> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceGallery create(Ref ref) {
    return deviceGallery(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceGallery value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceGallery>(value),
    );
  }
}

String _$deviceGalleryHash() => r'73daa529d5ab4c28bb4171e137984180d7a69ec2';
