import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/team/domain/invitation.dart';
import 'package:ordo/features/team/presentation/team_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Вход в магазин по коду приглашения вместо регистрации своего.
class JoinScreen extends ConsumerStatefulWidget {
  const new({this.onBack, super.key});

  /// Назад к регистрации магазина.
  final VoidCallback? onBack;

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  final _name = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  void _submit() => ref
      .read(joinViewModelProvider.notifier)
      .join(code: _code.text, fullName: _name.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(joinViewModelProvider);
    final codeError = switch (state.error) {
      InviteCodeEmpty() || InviteCodeInvalid() => l10n.joinErrorCodeFormat,
      InviteNotFound() => l10n.joinErrorNotFound,
      InviteUsed() => l10n.joinErrorUsed,
      InviteExpired() => l10n.joinErrorExpired,
      _ => null,
    };
    final otherError = switch (state.error) {
      AlreadyMember() => l10n.joinErrorAlreadyMember,
      JoinNetworkError() => l10n.joinErrorNetwork,
      JoinUnexpected() => l10n.joinErrorUnexpected,
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            if (widget.onBack case final back?)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: back,
                  icon: const Icon(OrdoIcons.arrowBack),
                ),
              ),
            const SizedBox(height: OrdoSpacing.md),
            Text(l10n.joinTitle, style: OrdoTypography.headline),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              l10n.joinSubtitle,
              style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.xl),
            OrdoTextField(
              label: l10n.joinName,
              controller: _name,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoTextField(
              label: l10n.joinCode,
              hint: 'ABCDE 12345',
              controller: _code,
              errorText: codeError,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            if (otherError != null) ...[
              const SizedBox(height: OrdoSpacing.md),
              Text(
                otherError,
                style: OrdoTypography.bodySmall.copyWith(
                  color: OrdoColors.danger,
                ),
              ),
            ],
            const SizedBox(height: OrdoSpacing.xl),
            OrdoButton(
              label: state.isJoining ? l10n.joinJoining : l10n.joinSubmit,
              onPressed: state.isJoining ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
