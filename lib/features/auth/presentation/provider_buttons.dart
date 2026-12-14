import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/presentation/auth_error_text.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «или» и кнопки Telegram и Google в ряд. Ни одна не подключена — пусто.
class ProviderButtons extends ConsumerWidget {
  const new({required this.onOpen, super.key});

  /// `null` — сейчас идёт вход по номеру.
  final ValueChanged<SignInProvider>? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(signInProvidersProvider);
    if (providers.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.md),
          child: Row(
            spacing: OrdoSpacing.md,
            children: [
              const Expanded(child: Divider(color: OrdoColors.border)),
              Text(
                l10n.signInOr,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
              const Expanded(child: Divider(color: OrdoColors.border)),
            ],
          ),
        ),
        Row(
          spacing: OrdoSpacing.sm + 2,
          children: [
            for (final provider in providers)
              Expanded(
                child: _ProviderButton(
                  provider: provider,
                  onPressed: onOpen == null ? null : () => onOpen!(provider),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Белая капсула: знак стоит на своём фоне, как просят правила его владельца.
class _ProviderButton extends StatelessWidget {
  const new({required this.provider, required this.onPressed});

  final SignInProvider provider;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final name = providerName(provider);
    return Pressable(
      semanticLabel: AppLocalizations.of(context).signInWith(name),
      onPressed: onPressed,
      child: ExcludeSemantics(
        child: Container(
          height: OrdoSizes.control,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: OrdoColors.surface,
            borderRadius: OrdoRadii.pillAll,
            border: Border.all(color: OrdoColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: OrdoSpacing.sm + 2,
            children: [
              SignInMark(switch (provider) {
                SignInProvider.telegram => SignInBrand.telegram,
                SignInProvider.google => SignInBrand.google,
              }, size: 22),
              Text(name, style: OrdoTypography.label),
            ],
          ),
        ),
      ),
    );
  }
}
