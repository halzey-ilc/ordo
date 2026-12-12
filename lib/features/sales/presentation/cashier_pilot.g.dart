// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cashier_pilot.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Помощник собирает чек на экране кассы по шагам, человек видит каждый и
/// может прервать касанием. Продажу не проводит: деньги принимает человек.

@ProviderFor(CashierPilot)
final cashierPilotProvider = CashierPilotProvider._();

/// Помощник собирает чек на экране кассы по шагам, человек видит каждый и
/// может прервать касанием. Продажу не проводит: деньги принимает человек.
final class CashierPilotProvider
    extends $NotifierProvider<CashierPilot, PilotState?> {
  /// Помощник собирает чек на экране кассы по шагам, человек видит каждый и
  /// может прервать касанием. Продажу не проводит: деньги принимает человек.
  CashierPilotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cashierPilotProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cashierPilotHash();

  @$internal
  @override
  CashierPilot create() => CashierPilot();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PilotState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PilotState?>(value),
    );
  }
}

String _$cashierPilotHash() => r'00d30b20bc1c53aa94fee459f7321ab9697bd100';

/// Помощник собирает чек на экране кассы по шагам, человек видит каждый и
/// может прервать касанием. Продажу не проводит: деньги принимает человек.

abstract class _$CashierPilot extends $Notifier<PilotState?> {
  PilotState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PilotState?, PilotState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PilotState?, PilotState?>,
              PilotState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
