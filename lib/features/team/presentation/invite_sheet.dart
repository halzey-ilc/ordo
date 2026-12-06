import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/team/domain/invitation.dart';
import 'package:ordo/features/team/presentation/qr_code_view.dart';
import 'package:ordo/features/team/presentation/team_screen.dart';
import 'package:ordo/features/team/presentation/team_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

Future<void> showInviteSheet(
  BuildContext context, {
  required String orgId,
  required MemberRole myRole,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: OrdoColors.background,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
  ),
  builder: (_) => InviteSheet(orgId: orgId, myRole: myRole),
);

/// Выбор роли и точек, затем QR и код приглашения.
class InviteSheet extends ConsumerStatefulWidget {
  const new({required this.orgId, required this.myRole, super.key});

  final String orgId;
  final MemberRole myRole;

  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> {
  MemberRole _role = .seller;
  final _locations = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(inviteViewModelProvider);
    final locations =
        ref.watch(shopLocationsProvider(widget.orgId)).value ?? const [];
    // Администратор приглашает только продавцов (так же решает сервер).
    final roles = widget.myRole == MemberRole.owner
        ? const [MemberRole.seller, MemberRole.admin]
        : const [MemberRole.seller];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.teamInviteTitle, style: OrdoTypography.title),
              const SizedBox(height: OrdoSpacing.lg),
              if (state.invitation case final invitation?)
                _InvitationView(invitation: invitation)
              else ...[
                Text(l10n.teamInviteRole, style: OrdoTypography.label),
                const SizedBox(height: OrdoSpacing.sm),
                Wrap(
                  spacing: OrdoSpacing.sm,
                  children: [
                    for (final role in roles)
                      OrdoChip(
                        label: memberRoleLabel(l10n, role),
                        selected: _role == role,
                        onSelected: (_) => setState(() => _role = role),
                      ),
                  ],
                ),
                if (_role == MemberRole.seller) ...[
                  const SizedBox(height: OrdoSpacing.lg),
                  Text(l10n.teamInviteLocations, style: OrdoTypography.label),
                  const SizedBox(height: OrdoSpacing.sm),
                  Wrap(
                    spacing: OrdoSpacing.sm,
                    runSpacing: OrdoSpacing.sm,
                    children: [
                      for (final location in locations)
                        OrdoChip(
                          label: location.name,
                          selected: _locations.contains(location.id),
                          onSelected: (selected) => setState(
                            () => selected
                                ? _locations.add(location.id)
                                : _locations.remove(location.id),
                          ),
                        ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: OrdoSpacing.sm),
                  Text(
                    l10n.teamInviteAdminHint,
                    style: OrdoTypography.bodySmall.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ],
                if (switch (state.error) {
                      InviteNoLocations() => l10n.teamInviteErrorNoLocations,
                      TeamNetworkError() => l10n.teamInviteErrorNetwork,
                      InviteRoleNotAllowed() ||
                      TeamUnexpected() => l10n.teamInviteErrorUnexpected,
                      null => null,
                    }
                    case final message?) ...[
                  const SizedBox(height: OrdoSpacing.md),
                  Text(
                    message,
                    style: OrdoTypography.bodySmall.copyWith(
                      color: OrdoColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: OrdoSpacing.xl),
                OrdoButton(
                  label: state.isCreating
                      ? l10n.teamInviteCreating
                      : l10n.teamInviteCreate,
                  onPressed: state.isCreating
                      ? null
                      : () => ref
                            .read(inviteViewModelProvider.notifier)
                            .create(
                              orgId: widget.orgId,
                              role: _role,
                              locationIds: _role == MemberRole.seller
                                  ? _locations
                                  : const {},
                            ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InvitationView extends StatelessWidget {
  const new({required this.invitation});

  final Invitation invitation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = invitation.code;
    final expires = TimeOfDay.fromDateTime(invitation.expiresAt.toLocal());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: QrCodeView(data: code.value)),
        const SizedBox(height: OrdoSpacing.lg),
        Center(
          child: SelectableText(code.display, style: OrdoTypography.headline),
        ),
        const SizedBox(height: OrdoSpacing.xs),
        Text(
          l10n.teamInviteHowTo(expires.format(context)),
          textAlign: TextAlign.center,
          style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.xl),
        OrdoButton.secondary(
          label: l10n.teamInviteCopy,
          onPressed: () async {
            await Clipboard.setData(
              ClipboardData(text: l10n.teamInviteMessage(code.display)),
            );
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.teamInviteCopied)));
          },
        ),
      ],
    );
  }
}
