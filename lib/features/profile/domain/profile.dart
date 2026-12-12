import 'package:meta/meta.dart';

/// Свой профиль: как меня видят коллеги и магазины.
@immutable
final class Profile {
  const new({
    required this.id,
    this.name,
    this.phone,
    this.avatarPath,
    this.showToShops = false,
  });

  /// Имя длиннее в списке чатов не поместится.
  static const maxName = 60;

  final String id;
  final String? name;
  final String? phone;

  /// Фото в хранилище аватаров.
  final String? avatarPath;

  /// Покупатель разрешил магазинам видеть имя и фото. Иначе он для них
  /// «Покупатель».
  final bool showToShops;

  @override
  bool operator ==(Object other) =>
      other is Profile &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.avatarPath == avatarPath &&
      other.showToShops == showToShops;

  @override
  int get hashCode => Object.hash(id, name, phone, avatarPath, showToShops);
}

/// Профиль меняется на телефоне сразу, на сервер уходит из очереди.
abstract interface class ProfileRepository {
  Stream<Profile?> watchMine();

  /// Меняет только переданное. Пустое имя не сохраняется.
  Future<void> update({String? name, bool? showToShops});

  /// `null` — убрать фото.
  Future<void> setAvatar(String? path);
}
