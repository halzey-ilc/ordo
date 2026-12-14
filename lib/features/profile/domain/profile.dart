import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// Что человек выбрал при первом входе. Прав не даёт: магазин открывает
/// только членство в нём.
enum AccountKind { buyer, seller }

/// Свой профиль: как меня видят коллеги и магазины.
@immutable
final class Profile {
  const new({
    required this.id,
    this.name,
    this.phone,
    this.avatarPath,
    this.showToShops = false,
    this.kind,
    this.findable = true,
    this.nickname,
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

  /// Ник без «@»: по нему находят, не зная номера.
  final String? nickname;

  /// `null` — ещё не выбирал.
  final AccountKind? kind;

  /// Меня можно найти по номеру телефона и написать.
  final bool findable;

  @override
  bool operator ==(Object other) =>
      other is Profile &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.avatarPath == avatarPath &&
      other.showToShops == showToShops &&
      other.kind == kind &&
      other.findable == findable &&
      other.nickname == nickname;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    avatarPath,
    showToShops,
    kind,
    findable,
    nickname,
  );
}

/// Ник: латиница, цифры и «_», начинается с буквы, от 4 до 24 знаков.
/// Хранится строчными. То же правило проверяет сервер.
abstract final class Nickname {
  static const minLength = 4;
  static const maxLength = 24;

  static final _valid = RegExp(r'^[a-z][a-z0-9_]{3,23}$');

  /// Приводит набранное к виду, в котором ник хранится.
  static String clean(String raw) =>
      raw.trim().toLowerCase().replaceFirst('@', '');

  static bool isValid(String raw) => _valid.hasMatch(clean(raw));
}

/// Ник не сохранился.
final class NicknameFailure extends Failure {
  const new(this.reason);

  final NicknameProblem reason;

  @override
  String get debugMessage => 'Ник: ${reason.name}';
}

enum NicknameProblem { taken, invalid, offline }

/// Профиль меняется на телефоне сразу, на сервер уходит из очереди.
abstract interface class ProfileRepository {
  Stream<Profile?> watchMine();

  /// Меняет только переданное. Пустое имя не сохраняется.
  Future<void> update({
    String? name,
    bool? showToShops,
    AccountKind? kind,
    bool? findable,
  });

  /// `null` — убрать фото.
  Future<void> setAvatar(String? path);

  /// Ник меняется только онлайн: свободен ли он, знает сервер. Пустая
  /// строка убирает ник.
  Future<Result<void, NicknameFailure>> setNickname(String nickname);

  /// Какие из [nicknames] свободны, в том же порядке. Свой нынешний ник
  /// считается свободным.
  Future<Result<List<String>, NicknameFailure>> freeNicknames(
    List<String> nicknames,
  );
}
