import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/team/data/team_providers.dart';
import 'package:ordo/features/team/domain/invitation.dart';
import 'package:ordo/features/team/domain/team_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'team_view_model.g.dart';

@riverpod
Stream<MyMembership?> myMembership(Ref ref) =>
    ref.watch(teamRepositoryProvider).watchMyMembership();

@riverpod
Stream<List<TeamMember>> teamMembers(Ref ref, String orgId) =>
    ref.watch(teamRepositoryProvider).watchMembers(orgId);

@riverpod
Stream<List<ShopLocation>> shopLocations(Ref ref, String orgId) =>
    ref.watch(teamRepositoryProvider).watchLocations(orgId);

@immutable
final class InviteState {
  const new({this.isCreating = false, this.invitation, this.error});

  final bool isCreating;
  final Invitation? invitation;
  final TeamFailure? error;
}

/// Создание приглашения в листе «Пригласить сотрудника».
@riverpod
class InviteViewModel extends _$InviteViewModel {
  @override
  InviteState build() => const InviteState();

  Future<void> create({
    required String orgId,
    required MemberRole role,
    required Set<String> locationIds,
  }) async {
    if (state.isCreating) return;
    switch (InviteDraft.create(role: role, locationIds: locationIds)) {
      case Err(:final failure):
        state = InviteState(error: failure);
      case Ok(:final value):
        state = const InviteState(isCreating: true);
        final result = await ref
            .read(teamRepositoryProvider)
            .createInvitation(orgId, value);
        if (!ref.mounted) return;
        state = switch (result) {
          Ok(:final value) => InviteState(invitation: value),
          Err(:final failure) => InviteState(error: failure),
        };
    }
  }
}

@immutable
final class JoinState {
  const new({this.isJoining = false, this.error});

  final bool isJoining;
  final JoinFailure? error;
}

/// Вступление в магазин по коду приглашения.
@riverpod
class JoinViewModel extends _$JoinViewModel {
  @override
  JoinState build() => const JoinState();

  Future<void> join({required String code, required String fullName}) async {
    if (state.isJoining) return;
    switch (InviteCode.parse(code)) {
      case Err(:final failure):
        state = JoinState(error: failure);
      case Ok(:final value):
        state = const JoinState(isJoining: true);
        final name = fullName.trim();
        final result = await ref
            .read(teamRepositoryProvider)
            .acceptInvitation(value, fullName: name.isEmpty ? null : name);
        if (!ref.mounted) return;
        // Успех: ждём, пока членство придёт синхронизацией, и маршрутизатор
        // сам откроет каталог.
        state = switch (result) {
          Ok() => const JoinState(isJoining: true),
          Err(:final failure) => JoinState(error: failure),
        };
    }
  }
}
