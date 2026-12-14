import 'dart:async';

import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/onboarding/data/onboarding_providers.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:ordo/features/onboarding/domain/shop_place.dart';
import 'package:ordo/features/onboarding/presentation/shop_start.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_view_model.g.dart';

/// Шаги первого входа: зачем пришли, кто вы, затем магазин (F-01b, F-01c).
enum OnboardingStep { role, person, niche, shop }

@immutable
final class OnboardingState {
  const new({
    this.step = OnboardingStep.role,
    this.seller = false,
    this.niche = Niche.electronics,
    this.place = ShopPlace.tsum,
    this.isSaving = false,
    this.error,
    this.nicknameProblem,
  });

  final OnboardingStep step;

  /// Регистрирует магазин. Продавца спрашиваем подробнее, чем покупателя.
  final bool seller;
  final Niche niche;
  final ShopPlace place;
  final bool isSaving;
  final OnboardingFailure? error;

  /// Почему не сохранился ник.
  final NicknameProblem? nicknameProblem;

  OnboardingState copyWith({
    OnboardingStep? step,
    bool? seller,
    Niche? niche,
    ShopPlace? place,
    bool? isSaving,
    OnboardingFailure? error,
    NicknameProblem? nicknameProblem,
  }) => OnboardingState(
    step: step ?? this.step,
    seller: seller ?? this.seller,
    niche: niche ?? this.niche,
    place: place ?? this.place,
    isSaving: isSaving ?? this.isSaving,
    error: error,
    nicknameProblem: nicknameProblem,
  );
}

/// Регистрация магазина: ниша, затем магазин и точка. После успеха экран
/// сам не уходит: маршрутизатор увидит членство, когда оно придёт
/// синхронизацией, а [shopStartRequestProvider] подскажет, что открыть первым.
@riverpod
class OnboardingViewModel extends _$OnboardingViewModel {
  @override
  OnboardingState build() => const OnboardingState();

  /// «У меня магазин»: сначала о себе, потом о магазине.
  void startShop() =>
      state = state.copyWith(step: OnboardingStep.person, seller: true);

  /// «Покупаю». Имя уже знаем (Google, Telegram) — спрашивать нечего, и
  /// возвращается `true`: можно сразу в Маркет.
  Future<bool> chooseBuyer({required bool nameKnown}) async {
    if (!nameKnown) {
      state = state.copyWith(step: OnboardingStep.person, seller: false);
      return false;
    }
    await _rememberBuyer();
    return true;
  }

  /// Запоминаем на телефоне и на сервере: после перезапуска и на новом
  /// телефоне сразу откроется Маркет.
  Future<void> _rememberBuyer() =>
      ref.read(profileRepositoryProvider).update(kind: AccountKind.buyer);

  /// Имя сохраняем сразу: на следующих шагах оно уже не понадобится.
  /// `true` — покупатель готов, можно в Маркет.
  ///
  /// Пустой ник — не ошибка: его добавляют и потом, в настройках.
  Future<bool> savePerson({required String name, String nickname = ''}) async {
    if (name.trim().isEmpty || state.isSaving) return false;
    final profiles = ref.read(profileRepositoryProvider);
    if (!state.seller) {
      await profiles.update(name: name);
      await _rememberBuyer();
      return true;
    }
    if (nickname.trim().isNotEmpty) {
      state = state.copyWith(isSaving: true);
      final result = await profiles.setNickname(nickname);
      if (!ref.mounted) return false;
      if (result case Err(:final failure)) {
        state = state.copyWith(
          isSaving: false,
          nicknameProblem: failure.reason,
        );
        return false;
      }
    }
    await profiles.update(name: name);
    if (!ref.mounted) return false;
    state = state.copyWith(isSaving: false, step: OnboardingStep.niche);
    return false;
  }

  /// Ник правят: прошлая ошибка к нему больше не относится.
  void editNickname() {
    if (state.nicknameProblem != null) state = state.copyWith();
  }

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
    state = state.copyWith(
      step: switch (state.step) {
        OnboardingStep.shop => OnboardingStep.niche,
        OnboardingStep.niche => OnboardingStep.person,
        _ => OnboardingStep.role,
      },
    );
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
