import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/team/domain/invitation.dart';
import 'package:ordo/features/team/domain/team_repository.dart';
import 'package:ordo/features/team/presentation/invite_sheet.dart';
import 'package:ordo/features/team/presentation/team_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Подпись роли для экранов команды.
String memberRoleLabel(AppLocalizations l10n, MemberRole role) =>
    switch (role) {
      MemberRole.owner => l10n.teamRoleOwner,
      MemberRole.admin => l10n.teamRoleAdmin,
      MemberRole.seller => l10n.teamRoleSeller,
    };

/// Кнопка «Команда» в шапке. Видна только владельцу и администратору.
class TeamButton extends ConsumerWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membership = ref.watch(myMembershipProvider).value;
    if (membership == null || !membership.role.isManager) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: AppLocalizations.of(context).teamTitle,
      onPressed: onPressed,
      icon: const Icon(OrdoIcons.groupOutlined),
    );
  }
}

/// Сотрудники магазина и приглашение новых.
class TeamScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final membership = ref.watch(myMembershipProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teamTitle),
        backgroundColor: OrdoColors.background,
      ),
      body: SafeArea(
        child: membership == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _MemberList(orgId: membership.orgId)),
                  if (membership.role.isManager)
                    Padding(
                      padding: const EdgeInsets.all(OrdoSpacing.screen),
                      child: OrdoButton(
                        label: l10n.teamInvite,
                        onPressed: () => showInviteSheet(
                          context,
                          orgId: membership.orgId,
                          myRole: membership.role,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _MemberList extends ConsumerWidget {
  const new({required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(teamMembersProvider(orgId)).value ?? const [];
    return ListView.separated(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      itemCount: members.length,
      separatorBuilder: (_, _) => const SizedBox(height: OrdoSpacing.sm),
      itemBuilder: (context, index) => _MemberTile(member: members[index]),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const new({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = [
      memberRoleLabel(l10n, member.role),
      if (member.role == MemberRole.seller) ...member.locationNames,
    ].join(' · ');
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            member.name ?? member.phone ?? l10n.teamNoName,
            style: OrdoTypography.subtitle,
          ),
          const SizedBox(height: OrdoSpacing.xxs),
          Text(
            details,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
        ],
      ),
    );
  }
}
