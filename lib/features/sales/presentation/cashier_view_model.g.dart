// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cashier_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(canDiscountBelowMin)
final canDiscountBelowMinProvider = CanDiscountBelowMinProvider._();

final class CanDiscountBelowMinProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  CanDiscountBelowMinProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canDiscountBelowMinProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canDiscountBelowMinHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return canDiscountBelowMin(ref);
  }
}

String _$canDiscountBelowMinHash() =>
    r'b5ad2e3daaa80fb359fccf26840c2c0c70f465fe';

/// Отложенные чеки, срок которых вышел: помощник скажет о них один раз.

@ProviderFor(ExpiredHolds)
final expiredHoldsProvider = ExpiredHoldsProvider._();

/// Отложенные чеки, срок которых вышел: помощник скажет о них один раз.
final class ExpiredHoldsProvider
    extends $NotifierProvider<ExpiredHolds, List<HeldCart>> {
  /// Отложенные чеки, срок которых вышел: помощник скажет о них один раз.
  ExpiredHoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expiredHoldsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expiredHoldsHash();

  @$internal
  @override
  ExpiredHolds create() => ExpiredHolds();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<HeldCart> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<HeldCart>>(value),
    );
  }
}

String _$expiredHoldsHash() => r'f09801626c5602698e657cb51beac85b9e690d98';

/// Отложенные чеки, срок которых вышел: помощник скажет о них один раз.

abstract class _$ExpiredHolds extends $Notifier<List<HeldCart>> {
  List<HeldCart> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<HeldCart>, List<HeldCart>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<HeldCart>, List<HeldCart>>,
              List<HeldCart>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Касса: чек переживает переход между вкладками и закрытие приложения.

@ProviderFor(CashierViewModel)
final cashierViewModelProvider = CashierViewModelProvider._();

/// Касса: чек переживает переход между вкладками и закрытие приложения.
final class CashierViewModelProvider
    extends $NotifierProvider<CashierViewModel, CashierState> {
  /// Касса: чек переживает переход между вкладками и закрытие приложения.
  CashierViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cashierViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cashierViewModelHash();

  @$internal
  @override
  CashierViewModel create() => CashierViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CashierState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CashierState>(value),
    );
  }
}

String _$cashierViewModelHash() => r'a794d61b3bc21e8ffc48ed0bc24a9517be4367ae';

/// Касса: чек переживает переход между вкладками и закрытие приложения.

abstract class _$CashierViewModel extends $Notifier<CashierState> {
  CashierState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CashierState, CashierState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CashierState, CashierState>,
              CashierState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
