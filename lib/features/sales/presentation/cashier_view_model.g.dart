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

/// Касса: чек живёт, пока открыто приложение, и переживает переход
/// между вкладками.

@ProviderFor(CashierViewModel)
final cashierViewModelProvider = CashierViewModelProvider._();

/// Касса: чек живёт, пока открыто приложение, и переживает переход
/// между вкладками.
final class CashierViewModelProvider
    extends $NotifierProvider<CashierViewModel, CashierState> {
  /// Касса: чек живёт, пока открыто приложение, и переживает переход
  /// между вкладками.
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

String _$cashierViewModelHash() => r'61e2c64f3dd045d6cf2e2c20efb545ce307d6b4c';

/// Касса: чек живёт, пока открыто приложение, и переживает переход
/// между вкладками.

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
