import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/team/domain/invitation.dart';
import 'package:ordo/features/team/domain/team_repository.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('team');

/// Сигнатура вызова серверной функции; в тестах подменяется.
typedef RpcCall = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// Команда читается из локальной базы, приглашения создаёт сервер.
final class PowerSyncTeamRepository implements TeamRepository {
  new({required this._db, required this._currentUserId, required this._rpc});

  /// Рабочая сборка: вызовы идут в Supabase.
  factory supabase({
    required PowerSyncDatabase db,
    required SupabaseClient client,
  }) => PowerSyncTeamRepository(
    db: db,
    currentUserId: () => client.auth.currentUser?.id,
    rpc: (function, params) => client.rpc<Object?>(function, params: params),
  );

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;
  final RpcCall _rpc;

  @override
  Stream<MyMembership?> watchMyMembership() {
    final userId = _currentUserId();
    if (userId == null) return Stream.value(null);
    return _db
        .watch(
          'SELECT org_id, role FROM memberships '
          'WHERE user_id = ? AND is_active = 1 LIMIT 1',
          parameters: [userId],
        )
        .map((rows) {
          if (rows.isEmpty) return null;
          final role = MemberRole.fromCode(rows.first['role'] as String?);
          if (role == null) return null;
          return MyMembership(
            orgId: rows.first['org_id']! as String,
            role: role,
          );
        })
        .distinct();
  }

  @override
  Stream<List<TeamMember>> watchMembers(String orgId) => _db
      .watch(
        '''
        SELECT m.id, m.user_id, m.role, p.full_name, p.phone, p.avatar_path,
               (SELECT group_concat(l.name, char(10))
                FROM membership_locations ml
                JOIN locations l ON l.id = ml.location_id
                WHERE ml.membership_id = m.id) AS location_names
        FROM memberships m
        LEFT JOIN profiles p ON p.id = m.user_id
        WHERE m.org_id = ? AND m.is_active = 1
        ORDER BY CASE m.role WHEN 'owner' THEN 0 WHEN 'admin' THEN 1 ELSE 2 END,
                 p.full_name
        ''',
        parameters: [orgId],
      )
      .map(
        (rows) => [
          for (final row in rows)
            if (MemberRole.fromCode(row['role'] as String?) case final role?)
              TeamMember(
                id: row['id']! as String,
                userId: row['user_id'] as String?,
                role: role,
                name: row['full_name'] as String?,
                phone: row['phone'] as String?,
                avatarPath: row['avatar_path'] as String?,
                locationNames: switch (row['location_names']) {
                  final String names => names.split('\n')..sort(),
                  _ => const [],
                },
              ),
        ],
      );

  @override
  Stream<List<ShopLocation>> watchLocations(String orgId) => _db
      .watch(
        'SELECT id, name FROM locations '
        'WHERE org_id = ? AND is_active = 1 ORDER BY name',
        parameters: [orgId],
      )
      .map(
        (rows) => [
          for (final row in rows)
            ShopLocation(
              id: row['id']! as String,
              name: row['name']! as String,
            ),
        ],
      );

  @override
  Future<Result<Invitation, TeamFailure>> createInvitation(
    String orgId,
    InviteDraft draft,
  ) async {
    try {
      final rows = await _rpc('create_invitation', {
        'p_org_id': orgId,
        'p_role': draft.role.code,
        'p_location_ids': draft.locationIds.toList(),
      });
      final row = (rows! as List<Object?>).first! as Map<String, Object?>;
      final code = InviteCode.parse(row['code']! as String).valueOrNull;
      if (code == null) return const Err(TeamUnexpected('Сервер вернул код'));
      return Ok(
        Invitation(
          code: code,
          expiresAt: DateTime.parse(row['expires_at']! as String),
        ),
      );
    } on PostgrestException catch (e) {
      _log.warning('Сервер не создал приглашение', e);
      return Err(mapTeamError(e.message));
    } on Exception catch (e) {
      _log.info('Нет связи при создании приглашения', e);
      return const Err(TeamNetworkError());
    }
  }

  @override
  Future<Result<String, JoinFailure>> acceptInvitation(
    InviteCode code, {
    String? fullName,
  }) async {
    try {
      final orgId = await _rpc('accept_invitation', {
        'p_code': code.value,
        'p_full_name': fullName,
      });
      return Ok(orgId! as String);
    } on PostgrestException catch (e) {
      _log.info('Приглашение не принято', e);
      return Err(mapJoinError(e.message));
    } on Exception catch (e) {
      _log.info('Нет связи при принятии приглашения', e);
      return const Err(JoinNetworkError());
    }
  }

  /// Коды ошибок совпадают с текстами `raise exception` в 0006_invitations.
  @visibleForTesting
  static TeamFailure mapTeamError(String message) => switch (message) {
    'no_locations' => const InviteNoLocations(),
    'invalid_role' => const InviteRoleNotAllowed(),
    _ => TeamUnexpected(message),
  };

  @visibleForTesting
  static JoinFailure mapJoinError(String message) => switch (message) {
    'invite_not_found' => const InviteNotFound(),
    'invite_used' => const InviteUsed(),
    'invite_expired' => const InviteExpired(),
    'already_member' => const AlreadyMember(),
    _ => JoinUnexpected(message),
  };
}
