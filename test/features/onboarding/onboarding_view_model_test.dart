import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/onboarding/data/onboarding_providers.dart';
import 'package:ordo/features/onboarding/domain/onboarding_repository.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:ordo/features/onboarding/domain/shop_place.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_view_model.dart';
import 'package:ordo/features/onboarding/presentation/shop_start.dart';

class _MockOnboarding extends Mock implements OnboardingRepository;

void main() {
  late _MockOnboarding repo;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(
      (ShopDraft.create(
        shopName: 'x',
        niche: Niche.electronics,
        locationName: 'y',
      ) as Ok<ShopDraft, OnboardingFailure>).value,
    );
  });

  setUp(() {
    repo = _MockOnboarding();
    container = ProviderContainer(
      overrides: [onboardingRepositoryProvider.overrideWithValue(repo)],
    )..listen(onboardingViewModelProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  OnboardingViewModel vm() =>
      container.read(onboardingViewModelProvider.notifier);
  OnboardingState state() => container.read(onboardingViewModelProvider);

  Future<void> submit({
    String shop = 'Smart Point',
    String other = '',
    String spot = '3 этаж, бутик 314',
    ShopStart start = ShopStart.cashier,
  }) =>
      vm().submit(shopName: shop, otherPlace: other, spot: spot, start: start);

  test('недоступную нишу выбрать нельзя', () {
    vm().selectNiche(Niche.clothing);
    expect(state().niche, Niche.electronics);
  });

  test('шаги: дальше и назад', () {
    vm().next();
    expect(state().step, OnboardingStep.shop);
    vm().back();
    expect(state().step, OnboardingStep.niche);
  });

  test('ЦУМ: название точки берётся из места, этаж — в адрес', () async {
    when(() => repo.createShop(any())).thenAnswer((_) async => const Ok('org'));
    await submit();
    final draft =
        verify(() => repo.createShop(captureAny())).captured.single
            as ShopDraft;
    expect(draft.locationName, 'ЦУМ');
    expect(draft.locationAddress, '3 этаж, бутик 314');
    expect(draft.niche, Niche.electronics);
  });

  test('«Другое» без названия точки — ошибка, сервер не вызывается', () async {
    vm().selectPlace(ShopPlace.other);
    await submit();
    expect(state().error, isA<LocationNameEmpty>());
    verifyNever(() => repo.createShop(any()));
  });

  test('пустое название магазина — ошибка', () async {
    await submit(shop: '  ');
    expect(state().error, isA<ShopNameEmpty>());
  });

  test(
    'успех запоминает, что открыть первым, и держит «сохраняется»',
    () async {
      when(() => repo.createShop(any()))
          .thenAnswer((_) async => const Ok('org'));
      await submit(start: ShopStart.receipt);
      expect(state().isSaving, isTrue);
      final request = container.read(shopStartRequestProvider.notifier);
      expect(request.take(), ShopStart.receipt);
      expect(request.take(), isNull);
    },
  );

  test('ошибка сети снимает «сохраняется» и показывает ошибку', () async {
    when(() => repo.createShop(any()))
        .thenAnswer((_) async => const Err(OnboardingNetworkError()));
    await submit();
    expect(state().isSaving, isFalse);
    expect(state().error, isA<OnboardingNetworkError>());
    expect(container.read(shopStartRequestProvider), isNull);
  });
}
