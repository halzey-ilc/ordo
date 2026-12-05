import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/team/data/powersync_team_repository.dart';
import 'package:ordo/features/team/domain/invitation.dart';

void main() {
  group('InviteCode.parse', () {
    test('принимает код строчными, с пробелами и дефисами', () {
      final code = InviteCode.parse(' abcde-12 345 ').valueOrNull;

      expect(code?.value, 'ABCDE12345');
      expect(code?.display, 'ABCDE 12345');
    });

    test('пустой ввод', () {
      expect(InviteCode.parse('  ').failureOrNull, isA<InviteCodeEmpty>());
    });

    test('не та длина и похожие буквы отклоняются', () {
      expect(
        InviteCode.parse('ABCDE1234').failureOrNull,
        isA<InviteCodeInvalid>(),
      );
      // O и I не используются: их путают с 0 и 1.
      expect(
        InviteCode.parse('ABCDO12345').failureOrNull,
        isA<InviteCodeInvalid>(),
      );
      expect(
        InviteCode.parse('ABCDI12345').failureOrNull,
        isA<InviteCodeInvalid>(),
      );
    });
  });

  group('InviteDraft.create', () {
    test('продавцу нужна точка', () {
      expect(
        InviteDraft.create(
          role: MemberRole.seller,
          locationIds: {},
        ).failureOrNull,
        isA<InviteNoLocations>(),
      );
    });

    test('администратор без точек — можно', () {
      final draft = InviteDraft.create(
        role: MemberRole.admin,
        locationIds: {},
      ).valueOrNull;

      expect(draft?.role, MemberRole.admin);
    });

    test('владельца приглашением не назначить', () {
      expect(
        InviteDraft.create(
          role: MemberRole.owner,
          locationIds: {'l1'},
        ).failureOrNull,
        isA<InviteRoleNotAllowed>(),
      );
    });
  });

  test('MemberRole: только продавец не управляет командой', () {
    expect(MemberRole.fromCode('owner')?.isManager, isTrue);
    expect(MemberRole.fromCode('admin')?.isManager, isTrue);
    expect(MemberRole.fromCode('seller')?.isManager, isFalse);
    expect(MemberRole.fromCode('boss'), isNull);
  });

  test('ошибки сервера переводятся в понятные причины', () {
    expect(
      PowerSyncTeamRepository.mapJoinError('invite_used'),
      isA<InviteUsed>(),
    );
    expect(
      PowerSyncTeamRepository.mapJoinError('invite_expired'),
      isA<InviteExpired>(),
    );
    expect(
      PowerSyncTeamRepository.mapJoinError('invite_not_found'),
      isA<InviteNotFound>(),
    );
    expect(
      PowerSyncTeamRepository.mapJoinError('already_member'),
      isA<AlreadyMember>(),
    );
    expect(
      PowerSyncTeamRepository.mapJoinError('что-то ещё'),
      isA<JoinUnexpected>(),
    );
    expect(
      PowerSyncTeamRepository.mapTeamError('no_locations'),
      isA<InviteNoLocations>(),
    );
  });
}
