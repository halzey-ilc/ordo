/// Публичный интерфейс модуля команды: сотрудники и приглашения.
library;

export 'domain/team_repository.dart' show TeamMember;
export 'presentation/invite_sheet.dart' show showInviteSheet;
export 'presentation/join_screen.dart' show JoinScreen;
export 'presentation/team_screen.dart'
    show TeamButton, TeamScreen, memberRoleLabel;
export 'presentation/team_view_model.dart'
    show myMembershipProvider, teamMembersProvider;
