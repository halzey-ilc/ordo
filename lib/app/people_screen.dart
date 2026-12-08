import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/audit/audit.dart';
import 'package:ordo/features/home/alerts_screen.dart';
import 'package:ordo/features/home/home_screen.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Люди»: смена, команда, тревоги и журнал. Отсюда же — склад и настройки.
class PeopleScreen extends ConsumerWidget {
  const new({required this.onTeam, required this.onMore, super.key});

  final VoidCallback onTeam;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    final manager = ref.watch(isManagerProvider).value ?? false;
    final members = location == null
        ? const <TeamMember>[]
        : ref.watch(teamMembersProvider(location.orgId)).value ?? const [];
    final alerts = ref.watch(shiftAlertsProvider).value ?? const [];

    void push(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xlg,
                OrdoSpacing.lg,
                OrdoSpacing.xlg,
                OrdoSpacing.md,
              ),
              child: Semantics(
                header: true,
                child: Text(l10n.peopleTitle, style: OrdoTypography.largeTitle),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: ShiftCard(
                onHistory: () => push(const SalesHistoryScreen()),
              ),
            ),
            OrdoSectionHeader(
              l10n.peopleTeam,
              trailing: manager
                  ? GestureDetector(
                      onTap: onTeam,
                      child: Text(
                        l10n.teamInvite,
                        style: OrdoTypography.label.copyWith(
                          color: OrdoColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            OrdoGroup(
              children: [
                for (final member in members)
                  OrdoRow(
                    leading: OrdoAvatar(member.name ?? member.phone ?? '?'),
                    title: member.name ?? member.phone ?? l10n.teamNoName,
                    subtitle: [
                      memberRoleLabel(l10n, member.role),
                      ...member.locationNames,
                    ].join(' · '),
                    onTap: manager ? onTeam : null,
                  ),
                if (members.isEmpty)
                  OrdoRow(title: l10n.moreTeam, onTap: onTeam),
              ],
            ),
            OrdoSectionHeader(l10n.peopleAlerts),
            OrdoGroup(
              children: [
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.shield_outlined,
                    color: OrdoColors.danger,
                  ),
                  title: l10n.alertsTitle,
                  subtitle: alerts.isEmpty ? l10n.homeControlEmpty : null,
                  trailing: alerts.isEmpty
                      ? null
                      : OrdoBadge(
                          '${alerts.length}',
                          tone: OrdoBadgeTone.danger,
                        ),
                  chevron: true,
                  onTap: () => push(const AlertsScreen()),
                ),
                if (manager)
                  OrdoRow(
                    leading: const OrdoIconTile(Icons.history),
                    title: l10n.auditTitle,
                    onTap: () => push(const AuditScreen()),
                  ),
              ],
            ),
            OrdoSectionHeader(l10n.peopleSettings),
            OrdoGroup(
              children: [
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.tune,
                    color: OrdoColors.offline,
                  ),
                  title: l10n.peopleTools,
                  onTap: onMore,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
