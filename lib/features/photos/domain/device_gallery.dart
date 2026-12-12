import 'dart:typed_data';

/// Альбом на телефоне. Пустое имя — все фото: система называет их по-своему,
/// часто по-английски.
typedef GalleryAlbum = ({String id, String name, int count});

/// Фото на телефоне: только ссылка, сам снимок читается по требованию.
typedef GalleryPhoto = ({String id, int width, int height});

/// Галерея телефона. Сервер о ней не знает: наружу уходит только то, что
/// человек сам отметил и отправил.
abstract interface class DeviceGallery {
  /// Просит доступ, если о нём ещё не спрашивали. `false` — не дали.
  Future<bool> open();

  /// Настройки приложения: доступ, который запретили, включают там.
  Future<void> openSettings();

  /// Первый альбом — все фото. Пустые альбомы не показываем.
  Future<List<GalleryAlbum>> albums();

  /// Фото альбома от новых к старым.
  Future<List<GalleryPhoto>> photos(String albumId, int from, int to);

  /// Уменьшенный квадрат для сетки.
  Future<Uint8List?> thumbnail(GalleryPhoto photo);

  /// Снимок для отправки: JPEG, длинная сторона не больше 1280.
  Future<Uint8List?> forSending(GalleryPhoto photo);
}
