// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Хранилище живёт всё время работы приложения: раз в минуту досылает
/// фото, снятые без сети.

@ProviderFor(photoStore)
final photoStoreProvider = PhotoStoreProvider._();

/// Хранилище живёт всё время работы приложения: раз в минуту досылает
/// фото, снятые без сети.

final class PhotoStoreProvider
    extends $FunctionalProvider<PhotoStore, PhotoStore, PhotoStore>
    with $Provider<PhotoStore> {
  /// Хранилище живёт всё время работы приложения: раз в минуту досылает
  /// фото, снятые без сети.
  PhotoStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoStoreHash();

  @$internal
  @override
  $ProviderElement<PhotoStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoStore create(Ref ref) {
    return photoStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoStore>(value),
    );
  }
}

String _$photoStoreHash() => r'd150c35259f52578d0307dd5cd6a343eeb80c29d';

/// Фото из переписки: свой закрытый бакет и своя папка.

@ProviderFor(chatPhotoStore)
final chatPhotoStoreProvider = ChatPhotoStoreProvider._();

/// Фото из переписки: свой закрытый бакет и своя папка.

final class ChatPhotoStoreProvider
    extends $FunctionalProvider<PhotoStore, PhotoStore, PhotoStore>
    with $Provider<PhotoStore> {
  /// Фото из переписки: свой закрытый бакет и своя папка.
  ChatPhotoStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatPhotoStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatPhotoStoreHash();

  @$internal
  @override
  $ProviderElement<PhotoStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoStore create(Ref ref) {
    return chatPhotoStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoStore>(value),
    );
  }
}

String _$chatPhotoStoreHash() => r'848624694c171792538bd587189889578f70fb4c';

/// Фото конкретных телефонов: закрытый бакет, на коробке виден весь IMEI.

@ProviderFor(unitPhotoStore)
final unitPhotoStoreProvider = UnitPhotoStoreProvider._();

/// Фото конкретных телефонов: закрытый бакет, на коробке виден весь IMEI.

final class UnitPhotoStoreProvider
    extends $FunctionalProvider<PhotoStore, PhotoStore, PhotoStore>
    with $Provider<PhotoStore> {
  /// Фото конкретных телефонов: закрытый бакет, на коробке виден весь IMEI.
  UnitPhotoStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unitPhotoStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unitPhotoStoreHash();

  @$internal
  @override
  $ProviderElement<PhotoStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoStore create(Ref ref) {
    return unitPhotoStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoStore>(value),
    );
  }
}

String _$unitPhotoStoreHash() => r'52d10892eae2681b22f3f4dacfeb8c6edec4e092';

/// Фото людей и групп.

@ProviderFor(avatarStore)
final avatarStoreProvider = AvatarStoreProvider._();

/// Фото людей и групп.

final class AvatarStoreProvider
    extends $FunctionalProvider<PhotoStore, PhotoStore, PhotoStore>
    with $Provider<PhotoStore> {
  /// Фото людей и групп.
  AvatarStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarStoreHash();

  @$internal
  @override
  $ProviderElement<PhotoStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoStore create(Ref ref) {
    return avatarStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoStore>(value),
    );
  }
}

String _$avatarStoreHash() => r'c2fab74eafca37ac465812ffa60d5203e894947c';
