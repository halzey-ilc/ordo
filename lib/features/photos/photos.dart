/// Публичный интерфейс модуля фото: снимок, очередь отправки, кэш.
library;

export 'data/device_gallery_provider.dart' show deviceGalleryProvider;
export 'data/photo_providers.dart'
    show
        avatarStoreProvider,
        chatPhotoStoreProvider,
        photoStoreProvider,
        unitPhotoStoreProvider;
export 'data/photo_store.dart' show uploadTypes;
export 'domain/device_gallery.dart';
export 'presentation/avatar_picker.dart' show AvatarPicker;
export 'presentation/person_avatar.dart'
    show PersonAvatar, PersonAvatarView, pickAvatarBytes;
export 'presentation/product_photo.dart'
    show PhotoShelf, ProductPhoto, StoredPhoto, pickPhotoBytes, pickPhotoSource;
