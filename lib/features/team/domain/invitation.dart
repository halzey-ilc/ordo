import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// Роль участника магазина.
enum MemberRole {
  owner('owner'),
  admin('admin'),
  seller('seller');

  new(this.code);

  /// Значение в базе (`memberships.role`).
  final String code;

  bool get isManager => this != seller;

  static MemberRole? fromCode(String? code) {
    for (final role in values) {
      if (role.code == code) return role;
    }
    return null;
  }
}

/// Одноразовый код приглашения: 10 символов без похожих букв (I, L, O, U).
@immutable
final class InviteCode {
  const new _(this.value);

  static const length = 10;
  static final _valid = RegExp(r'^[0-9A-HJKMNP-TV-Z]{10}$');

  /// Принимает код в любом виде: строчными, с пробелами и дефисами,
  /// как его продиктовали или скопировали из сообщения.
  static Result<InviteCode, JoinFailure> parse(String input) {
    final code = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    if (code.isEmpty) return const Err(InviteCodeEmpty());
    if (!_valid.hasMatch(code)) return const Err(InviteCodeInvalid());
    return Ok(InviteCode._(code));
  }

  final String value;

  /// Для показа: две группы по пять символов, так код легче продиктовать.
  String get display => '${value.substring(0, 5)} ${value.substring(5)}';

  @override
  bool operator ==(Object other) => other is InviteCode && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Параметры приглашения. Создаётся только через [create].
@immutable
final class InviteDraft {
  const new _({required this.role, required this.locationIds});

  static Result<InviteDraft, TeamFailure> create({
    required MemberRole role,
    required Set<String> locationIds,
  }) {
    if (role == MemberRole.owner) return const Err(InviteRoleNotAllowed());
    // Продавец без точки не увидит ни одного товара на остатке.
    if (role == MemberRole.seller && locationIds.isEmpty) {
      return const Err(InviteNoLocations());
    }
    return Ok(
      InviteDraft._(role: role, locationIds: Set.unmodifiable(locationIds)),
    );
  }

  final MemberRole role;
  final Set<String> locationIds;
}

/// Созданное приглашение. Код показывается один раз: на сервере только хеш.
@immutable
final class Invitation {
  const new({required this.code, required this.expiresAt});

  final InviteCode code;
  final DateTime expiresAt;
}

/// Ошибки управления командой.
sealed class TeamFailure extends Failure {
  const new();
}

final class InviteNoLocations extends TeamFailure {
  const new();

  @override
  String get debugMessage => 'Продавцу не выбрана точка';
}

final class InviteRoleNotAllowed extends TeamFailure {
  const new();

  @override
  String get debugMessage => 'Эту роль нельзя выдать приглашением';
}

final class TeamNetworkError extends TeamFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи с сервером';
}

final class TeamUnexpected extends TeamFailure {
  const new(this.details);

  final String details;

  @override
  String get debugMessage => details;
}

/// Ошибки при вступлении в магазин по коду.
sealed class JoinFailure extends Failure {
  const new();
}

final class InviteCodeEmpty extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Код не введён';
}

final class InviteCodeInvalid extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Код не похож на код приглашения';
}

final class InviteNotFound extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Приглашение не найдено';
}

final class InviteUsed extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Приглашение уже использовано';
}

final class InviteExpired extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Срок приглашения истёк';
}

final class AlreadyMember extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Пользователь уже работает в магазине';
}

final class JoinNetworkError extends JoinFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи с сервером';
}

final class JoinUnexpected extends JoinFailure {
  const new(this.details);

  final String details;

  @override
  String get debugMessage => details;
}
