import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/team/domain/invitation.dart';

/// Членство текущего пользователя.
@immutable
final class MyMembership {
  const new({required this.orgId, required this.role});

  final String orgId;
  final MemberRole role;

  @override
  bool operator ==(Object other) =>
      other is MyMembership && other.orgId == orgId && other.role == role;

  @override
  int get hashCode => Object.hash(orgId, role);
}

/// Участник магазина в списке команды.
@immutable
final class TeamMember {
  const new({
    required this.id,
    required this.role,
    required this.locationNames,
    this.userId,
    this.name,
    this.phone,
    this.avatarPath,
  });

  /// Членство в магазине (`memberships.id`).
  final String id;

  /// Учётная запись: по ней сервер пишет, кто продал и кто отменил.
  final String? userId;
  final MemberRole role;
  final String? name;
  final String? phone;

  /// Фото из профиля.
  final String? avatarPath;
  final List<String> locationNames;
}

/// Точка магазина для выбора в приглашении.
@immutable
final class ShopLocation {
  const new({required this.id, required this.name});

  final String id;
  final String name;
}

abstract interface class TeamRepository {
  /// `null` — у пользователя нет активного членства.
  Stream<MyMembership?> watchMyMembership();

  Stream<List<TeamMember>> watchMembers(String orgId);

  Stream<List<ShopLocation>> watchLocations(String orgId);

  /// Требует сети: код создаёт сервер.
  Future<Result<Invitation, TeamFailure>> createInvitation(
    String orgId,
    InviteDraft draft,
  );

  /// Требует сети. Возвращает id магазина.
  Future<Result<String, JoinFailure>> acceptInvitation(
    InviteCode code, {
    String? fullName,
  });
}
