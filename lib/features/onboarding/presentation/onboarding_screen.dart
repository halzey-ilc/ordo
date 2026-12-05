import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Регистрация магазина: имя владельца, магазин, ниша, первая точка.
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({this.onJoin, this.onMarket, super.key});

  /// Переход ко входу по коду приглашения.
  final VoidCallback? onJoin;

  /// Просто покупать на Ordo Market, без своего магазина.
  final VoidCallback? onMarket;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _owner = TextEditingController();
  final _shop = TextEditingController();
  final _location = TextEditingController();
  final _address = TextEditingController();
  Niche _niche = .electronics;

  @override
  void dispose() {
    _owner.dispose();
    _shop.dispose();
    _location.dispose();
    _address.dispose();
    super.dispose();
  }

  void _submit() => ref
      .read(onboardingViewModelProvider.notifier)
      .submit(
        shopName: _shop.text,
        niche: _niche,
        locationName: _location.text,
        locationAddress: _address.text,
        ownerName: _owner.text,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingViewModelProvider);
    final error = state.error;

    String nicheLabel(Niche niche) => switch (niche) {
      Niche.electronics => l10n.nicheElectronics,
      Niche.clothing => l10n.nicheClothing,
      Niche.market => l10n.nicheMarket,
      Niche.grocery => l10n.nicheGrocery,
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            const SizedBox(height: OrdoSpacing.xl),
            Text(l10n.onboardingTitle, style: OrdoTypography.headline),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              l10n.onboardingSubtitle,
              style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.xl),
            OrdoTextField(
              label: l10n.onboardingOwnerName,
              controller: _owner,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoTextField(
              label: l10n.onboardingShopName,
              hint: l10n.onboardingShopNameHint,
              controller: _shop,
              errorText: error is ShopNameEmpty
                  ? l10n.onboardingErrorShopName
                  : null,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OrdoSpacing.lg),
            Text(l10n.onboardingNiche, style: OrdoTypography.label),
            const SizedBox(height: OrdoSpacing.sm),
            Wrap(
              spacing: OrdoSpacing.sm,
              runSpacing: OrdoSpacing.sm,
              children: [
                for (final niche in Niche.values)
                  OrdoChip(
                    label: niche.isAvailable
                        ? nicheLabel(niche)
                        : l10n.onboardingNicheSoon(nicheLabel(niche)),
                    selected: _niche == niche,
                    onSelected: niche.isAvailable
                        ? (_) => setState(() => _niche = niche)
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoTextField(
              label: l10n.onboardingLocationName,
              hint: l10n.onboardingLocationNameHint,
              controller: _location,
              errorText: error is LocationNameEmpty
                  ? l10n.onboardingErrorLocationName
                  : null,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoTextField(
              label: l10n.onboardingLocationAddress,
              controller: _address,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            if (switch (error) {
                  NameTooLong() => l10n.onboardingErrorTooLong,
                  OnboardingNetworkError() => l10n.onboardingErrorNetwork,
                  OnboardingUnexpected() ||
                  NicheNotAvailable() => l10n.onboardingErrorUnexpected,
                  _ => null,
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
              label: state.isSaving
                  ? l10n.onboardingCreating
                  : l10n.onboardingCreate,
              onPressed: state.isSaving ? null : _submit,
            ),
            if (widget.onJoin case final join?) ...[
              const SizedBox(height: OrdoSpacing.sm),
              OrdoButton.secondary(
                label: l10n.onboardingJoin,
                onPressed: state.isSaving ? null : join,
              ),
            ],
            if (widget.onMarket case final market?) ...[
              const SizedBox(height: OrdoSpacing.sm),
              TextButton(
                onPressed: state.isSaving ? null : market,
                child: Text(l10n.onboardingBuyer),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
