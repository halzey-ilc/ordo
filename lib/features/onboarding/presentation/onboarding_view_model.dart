import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/onboarding/data/onboarding_providers.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_view_model.g.dart';

@immutable
final class OnboardingState {
  const new({this.isSaving = false, this.error});

  final bool isSaving;
  final OnboardingFailure? error;
}

/// Создание магазина. После успеха экран сам не уходит: маршрутизатор
/// увидит членство, когда оно придёт синхронизацией.
@riverpod
class OnboardingViewModel extends _$OnboardingViewModel {
  @override
  OnboardingState build() => const OnboardingState();

  Future<void> submit({
    required String shopName,
    required Niche niche,
    required String locationName,
    required String locationAddress,
    required String ownerName,
  }) async {
    if (state.isSaving) return;
    final draft = ShopDraft.create(
      shopName: shopName,
      niche: niche,
      locationName: locationName,
      locationAddress: locationAddress,
      ownerName: ownerName,
    );
    switch (draft) {
      case Err(:final failure):
        state = OnboardingState(error: failure);
      case Ok(:final value):
        state = const OnboardingState(isSaving: true);
        final result = await ref
            .read(onboardingRepositoryProvider)
            .createShop(value);
        if (!ref.mounted) return;
        // Успех: оставляем «сохраняется», пока членство не придёт с сервера.
        state = switch (result) {
          Ok() => const OnboardingState(isSaving: true),
          Err(:final failure) => OnboardingState(error: failure),
        };
    }
  }
}
