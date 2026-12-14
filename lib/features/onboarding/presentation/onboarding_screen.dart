import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:ordo/features/onboarding/domain/shop_place.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_person_step.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_role_step.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_view_model.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_widgets.dart';
import 'package:ordo/features/onboarding/presentation/shop_start.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Первый вход: выбор «покупаю» или «магазин», имя, затем два шага
/// магазина — ниша (F-01b), магазин и точка (F-01c).
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({
    this.onJoin,
    this.onMarket,
    this.onBack,
    this.ownShop = false,
    super.key,
  });

  /// Переход ко входу по коду приглашения.
  final VoidCallback? onJoin;

  /// Выбрал «покупаю»: дальше Маркет.
  final VoidCallback? onMarket;

  /// Выбор уже сделан: «Открыть магазин» нажали в Маркете. Сразу к данным
  /// продавца, «назад» ведёт в Маркет.
  final bool ownShop;
  final VoidCallback? onBack;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _shop = TextEditingController();
  final _otherPlace = TextEditingController();
  final _spot = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (!widget.ownShop) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _viewModel.startShop();
    });
  }

  @override
  void dispose() {
    _shop.dispose();
    _otherPlace.dispose();
    _spot.dispose();
    super.dispose();
  }

  OnboardingViewModel get _viewModel =>
      ref.read(onboardingViewModelProvider.notifier);

  void _back() {
    final step = ref.read(onboardingViewModelProvider).step;
    if (widget.ownShop && step == OnboardingStep.person) {
      if (widget.onBack case final back?) return back();
      _viewModel.back();
    } else {
      _viewModel.back();
    }
  }

  Future<void> _buyer() async {
    final name = ref.read(myProfileProvider).value?.name ?? '';
    final ready = await _viewModel.chooseBuyer(nameKnown: name.isNotEmpty);
    if (ready && mounted) widget.onMarket?.call();
  }

  void _submit(ShopStart start) => unawaited(
    _viewModel.submit(
      shopName: _shop.text,
      otherPlace: _otherPlace.text,
      spot: _spot.text,
      start: start,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(onboardingViewModelProvider.select((s) => s.step));
    return PopScope(
      // Системная «назад» ведёт на шаг раньше, а не закрывает приложение.
      canPop: step == OnboardingStep.role,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: OrdoColors.background,
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: OrdoMotion.of(context, OrdoMotion.base),
            switchInCurve: OrdoMotion.curve,
            switchOutCurve: OrdoMotion.curve,
            child: switch (step) {
              OnboardingStep.person => OnboardingPersonStep(
                key: const ValueKey(OnboardingStep.person),
                onBack: _back,
                onBuyer: widget.onMarket,
              ),
              OnboardingStep.role => OnboardingRoleStep(
                key: const ValueKey(OnboardingStep.role),
                onBuyer: _buyer,
                onShop: _viewModel.startShop,
                onJoin: widget.onJoin,
              ),
              OnboardingStep.niche => _NicheStep(
                key: const ValueKey(OnboardingStep.niche),
                onBack: _back,
              ),
              OnboardingStep.shop => _ShopStep(
                key: const ValueKey(OnboardingStep.shop),
                shop: _shop,
                otherPlace: _otherPlace,
                spot: _spot,
                onSubmit: _submit,
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// F-01b. «Что вы продаёте?»
class _NicheStep extends ConsumerWidget {
  const new({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      onboardingViewModelProvider.select((s) => s.niche),
    );
    final viewModel = ref.read(onboardingViewModelProvider.notifier);

    return OnboardingStepLayout(
      content: [
        OnboardingStepHeader(step: 2, total: 3, onBack: onBack),
        const SizedBox(height: OrdoSpacing.xl),
        Text(l10n.onboardingNicheTitle, style: OrdoTypography.largeTitle),
        const SizedBox(height: OrdoSpacing.sm),
        Text(
          l10n.onboardingNicheSubtitle,
          style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.xl),
        for (final niche in Niche.values) ...[
          NicheCard(
            icon: _nicheIcon(niche),
            title: _nicheTitle(l10n, niche),
            subtitle: _nicheHint(l10n, niche),
            selected: niche == selected,
            available: niche.isAvailable,
            onTap: () => viewModel.selectNiche(niche),
          ),
          const SizedBox(height: OrdoSpacing.md - 2),
        ],
      ],
      bottom: [
        OrdoButton(label: l10n.onboardingNext, onPressed: viewModel.next),
      ],
    );
  }

  static IconData _nicheIcon(Niche niche) => switch (niche) {
    Niche.electronics => OrdoIcons.smartphone,
    Niche.clothing => OrdoIcons.checkroom,
    Niche.market => OrdoIcons.storefrontOutlined,
    Niche.grocery => OrdoIcons.shoppingBasketOutlined,
  };

  static String _nicheTitle(AppLocalizations l10n, Niche niche) =>
      switch (niche) {
        Niche.electronics => l10n.nicheElectronics,
        Niche.clothing => l10n.nicheClothing,
        Niche.market => l10n.nicheMarket,
        Niche.grocery => l10n.nicheGrocery,
      };

  static String _nicheHint(AppLocalizations l10n, Niche niche) =>
      switch (niche) {
        Niche.electronics => l10n.nicheElectronicsHint,
        Niche.clothing => l10n.nicheClothingHint,
        Niche.market => l10n.nicheMarketHint,
        Niche.grocery => l10n.nicheGroceryHint,
      };
}

/// F-01c. «Ваш магазин»: название, место и первое действие.
class _ShopStep extends ConsumerWidget {
  const new({
    required this.shop,
    required this.otherPlace,
    required this.spot,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController shop;
  final TextEditingController otherPlace;
  final TextEditingController spot;
  final ValueChanged<ShopStart> onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingViewModelProvider);
    final viewModel = ref.read(onboardingViewModelProvider.notifier);
    final error = state.error;
    final saving = state.isSaving;
    final commonError = switch (error) {
      NameTooLong() => l10n.onboardingErrorTooLong,
      OnboardingNetworkError() => l10n.onboardingErrorNetwork,
      OnboardingUnexpected() ||
      NicheNotAvailable() => l10n.onboardingErrorUnexpected,
      _ => null,
    };

    return OnboardingStepLayout(
      content: [
        OnboardingStepHeader(
          step: 3,
          total: 3,
          onBack: saving ? null : viewModel.back,
        ),
        const SizedBox(height: OrdoSpacing.xlg),
        Text(l10n.onboardingTitle, style: OrdoTypography.largeTitle),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoTextField(
          label: l10n.onboardingShopName,
          hint: l10n.onboardingShopNameHint,
          controller: shop,
          errorText: error is ShopNameEmpty
              ? l10n.onboardingErrorShopName
              : null,
          textInputAction: TextInputAction.next,
          enabled: !saving,
          autofocus: true,
        ),
        const SizedBox(height: OrdoSpacing.lg),
        Text(
          l10n.onboardingPlace,
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.xs),
        Wrap(
          spacing: OrdoSpacing.sm,
          children: [
            for (final place in ShopPlace.values)
              OrdoChip(
                label: switch (place) {
                  ShopPlace.tsum => l10n.onboardingPlaceTsum,
                  ShopPlace.oldBishkek => l10n.onboardingPlaceOldBishkek,
                  ShopPlace.other => l10n.onboardingPlaceOther,
                },
                selected: state.place == place,
                onSelected: saving ? null : (_) => viewModel.selectPlace(place),
              ),
          ],
        ),
        if (state.place == ShopPlace.other) ...[
          const SizedBox(height: OrdoSpacing.sm),
          OrdoTextField(
            label: l10n.onboardingLocationName,
            hint: l10n.onboardingLocationNameHint,
            controller: otherPlace,
            errorText: error is LocationNameEmpty
                ? l10n.onboardingErrorLocationName
                : null,
            textInputAction: TextInputAction.next,
            enabled: !saving,
          ),
        ],
        const SizedBox(height: OrdoSpacing.sm),
        OrdoTextField(
          label: l10n.onboardingSpot,
          hint: l10n.onboardingSpotHint,
          helperText: l10n.onboardingSpotHelper,
          controller: spot,
          textInputAction: TextInputAction.done,
          enabled: !saving,
        ),
        const SizedBox(height: OrdoSpacing.xl),
        OrdoCard(
          child: Row(
            children: [
              const OrdoIconTile(OrdoIcons.personAddAlt1Outlined),
              const SizedBox(width: OrdoSpacing.md),
              Expanded(
                child: Text(
                  l10n.onboardingInviteLater,
                  style: OrdoTypography.subhead.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (commonError != null) ...[
          const SizedBox(height: OrdoSpacing.md),
          Text(
            commonError,
            style: OrdoTypography.footnote.copyWith(color: OrdoColors.danger),
          ),
        ],
        const SizedBox(height: OrdoSpacing.lg),
      ],
      bottom: [
        OrdoButton(
          label: l10n.onboardingOpenCashier,
          loading: saving,
          onPressed: () => onSubmit(ShopStart.cashier),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoButton.secondary(
          label: l10n.onboardingReceiveFirst,
          onPressed: saving ? null : () => onSubmit(ShopStart.receipt),
        ),
      ],
    );
  }
}
