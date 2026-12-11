import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/onboarding/data/onboarding_providers.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:ordo/features/onboarding/domain/shop_place.dart';
import 'package:ordo/features/onboarding/presentation/shop_start.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_view_model.g.dart';

/// Шаги регистрации магазина (F-01b, F-01c).
enum OnboardingStep { niche, shop }

@immutable
final class OnboardingState {
  const new({
    this.step = OnboardingStep.niche,
    this.niche = Niche.electronics,
    this.place = ShopPlace.tsum,
    this.isSaving = false,
    this.error,
  });

  final OnboardingStep step;
  final Niche niche;
  final ShopPlace place;
  final bool isSaving;
  final OnboardingFailure? error;

  OnboardingState copyWith({
    OnboardingStep? step,
    Niche? niche,
    ShopPlace? place,
    bool? isSaving,
    OnboardingFailure? error,
  }) => OnboardingState(
    step: step ?? this.step,
    niche: niche ?? this.niche,
    place: place ?? this.place,
    isSaving: isSaving ?? this.isSaving,
    error: error,
  );
}

/// Регистрация магазина: ниша, затем магазин и точка. После успеха экран
/// сам не уходит: маршрутизатор увидит членство, когда оно придёт
/// синхронизацией, а [shopStartRequestProvider] подскажет, что открыть первым.
@riverpod
class OnboardingViewModel extends _$OnboardingViewModel {
  @override
  OnboardingState build() => const OnboardingState();

  /// Недоступную нишу выбрать нельзя: в Релизе 1 работает только техника.
  void selectNiche(Niche niche) {
    if (!niche.isAvailable || state.isSaving) return;
    state = state.copyWith(niche: niche);
  }

  void next() {
    if (state.isSaving) return;
    state = state.copyWith(step: OnboardingStep.shop);
  }

  void back() {
    if (state.isSaving) return;
    state = state.copyWith(step: OnboardingStep.niche);
  }

  void selectPlace(ShopPlace place) {
    if (state.isSaving) return;
    state = state.copyWith(place: place);
  }

  /// [otherPlace] — название точки, если выбрано «Другое».
  /// [spot] — этаж и бутик внутри торгового центра.
  Future<void> submit({
    required String shopName,
    required String otherPlace,
    required String spot,
    required ShopStart start,
  }) async {
    if (state.isSaving) return;
    final draft = ShopDraft.create(
      shopName: shopName,
      niche: state.niche,
      locationName: state.place.locationName ?? otherPlace,
      locationAddress: spot,
    );
    switch (draft) {
      case Err(:final failure):
        state = state.copyWith(error: failure);
      case Ok(:final value):
        state = state.copyWith(isSaving: true);
        final result = await ref
            .read(onboardingRepositoryProvider)
            .createShop(value);
        if (!ref.mounted) return;
        switch (result) {
          // Оставляем «сохраняется», пока членство не придёт с сервера.
          case Ok():
            ref.read(shopStartRequestProvider.notifier).request(start);
          case Err(:final failure):
            state = state.copyWith(isSaving: false, error: failure);
        }
    }
  }
}
