import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/team/data/powersync_team_repository.dart';
import 'package:ordo/features/team/domain/invitation.dart';
import 'package:ordo/features/team/domain/team_repository.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _org = 'org-1';
const _owner = 'user-owner';
const _seller = 'user-seller';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  String? currentUser;
  late List<(String, Map<String, Object?>)> calls;
  late Future<Object?> Function(String) answer;

  PowerSyncTeamRepository repository() => PowerSyncTeamRepository(
    db: db,
    currentUserId: () => currentUser,
    rpc: (function, params) {
      calls.add((function, params));
      return answer(function);
    },
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_team_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    currentUser = _owner;
    calls = [];
    answer = (_) async => null;
    // Данные в настоящем приложении приходят с сервера.
    await db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO locations (id, org_id, name, is_active) VALUES '
        "('l1', ?, 'ЦУМ', 1), ('l2', ?, 'Бета', 1), ('l3', ?, 'Закрыта', 0)",
        [_org, _org, _org],
      );
      await tx.execute(
        'INSERT INTO profiles (id, full_name, phone) VALUES '
        "(?, 'Азамат', '996555000001'), (?, NULL, '996555000002')",
        [_owner, _seller],
      );
      await tx.execute(
        'INSERT INTO memberships (id, org_id, user_id, role, is_active) VALUES '
        "('m1', ?, ?, 'owner', 1), ('m2', ?, ?, 'seller', 1)",
        [_org, _owner, _org, _seller],
      );
      await tx.execute(
        'INSERT INTO membership_locations '
        '(id, org_id, membership_id, location_id) VALUES '
        "('ml1', ?, 'm2', 'l2'), ('ml2', ?, 'm2', 'l1')",
        [_org, _org],
      );
    });
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('моё членство', () async {
    expect(
      await repository().watchMyMembership().first,
      const MyMembership(orgId: _org, role: MemberRole.owner),
    );
    currentUser = _seller;
    expect(
      (await repository().watchMyMembership().first)?.role,
      MemberRole.seller,
    );
    currentUser = 'stranger';
    expect(await repository().watchMyMembership().first, isNull);
  });

  test('команда: владелец первым, у продавца его точки', () async {
    final members = await repository().watchMembers(_org).first;

    expect(members.map((m) => m.role), [MemberRole.owner, MemberRole.seller]);
    expect(members.first.name, 'Азамат');
    expect(members.last.name, isNull);
    expect(members.last.phone, '996555000002');
    expect(members.last.locationNames, ['Бета', 'ЦУМ']);
  });

  test('для приглашения только открытые точки', () async {
    final locations = await repository().watchLocations(_org).first;

    expect(locations.map((l) => l.name), ['Бета', 'ЦУМ']);
  });

  test('создание приглашения передаёт роль и точки', () async {
    answer = (_) async => [
      {'code': 'ABCDE12345', 'expires_at': '2026-12-06T10:00:00+00:00'},
    ];
    final draft = InviteDraft.create(
      role: MemberRole.seller,
      locationIds: {'l1'},
    ).valueOrNull!;

    final result = await repository().createInvitation(_org, draft);

    expect(result.valueOrNull?.code.value, 'ABCDE12345');
    expect(result.valueOrNull?.expiresAt, DateTime.utc(2026, 12, 6, 10));
    expect(calls.single.$1, 'create_invitation');
    expect(calls.single.$2, {
      'p_org_id': _org,
      'p_role': 'seller',
      'p_location_ids': ['l1'],
    });
  });

  test('принятие: ошибка сервера и отсутствие сети', () async {
    final code = InviteCode.parse('ABCDE12345').valueOrNull!;
    answer = (_) async =>
        throw const PostgrestException(message: 'invite_used', code: 'P0001');
    expect(
      (await repository().acceptInvitation(code)).failureOrNull,
      isA<InviteUsed>(),
    );

    answer = (_) async => throw const SocketException('offline');
    expect(
      (await repository().acceptInvitation(code)).failureOrNull,
      isA<JoinNetworkError>(),
    );

    answer = (_) async => _org;
    final ok = await repository().acceptInvitation(code, fullName: 'Бекжан');
    expect(ok.valueOrNull, _org);
    expect(calls.last.$2, {'p_code': 'ABCDE12345', 'p_full_name': 'Бекжан'});
  });
}
