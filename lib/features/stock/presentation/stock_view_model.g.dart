// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(workLocations)
final workLocationsProvider = WorkLocationsProvider._();

final class WorkLocationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkLocation>>,
          List<WorkLocation>,
          Stream<List<WorkLocation>>
        >
    with
        $FutureModifier<List<WorkLocation>>,
        $StreamProvider<List<WorkLocation>> {
  WorkLocationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workLocationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workLocationsHash();

  @$internal
  @override
  $StreamProviderElement<List<WorkLocation>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WorkLocation>> create(Ref ref) {
    return workLocations(ref);
  }
}

String _$workLocationsHash() => r'14a9cd42de851cc893d530abe60cefc325542385';

/// Точка, в которой сейчас работает пользователь. По умолчанию — первая.

@ProviderFor(CurrentLocation)
final currentLocationProvider = CurrentLocationProvider._();

/// Точка, в которой сейчас работает пользователь. По умолчанию — первая.
final class CurrentLocationProvider
    extends $NotifierProvider<CurrentLocation, WorkLocation?> {
  /// Точка, в которой сейчас работает пользователь. По умолчанию — первая.
  CurrentLocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentLocationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentLocationHash();

  @$internal
  @override
  CurrentLocation create() => CurrentLocation();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkLocation? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkLocation?>(value),
    );
  }
}

String _$currentLocationHash() => r'e33622f896622b03601a47a175a27f5eb40d7fe3';

/// Точка, в которой сейчас работает пользователь. По умолчанию — первая.

abstract class _$CurrentLocation extends $Notifier<WorkLocation?> {
  WorkLocation? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkLocation?, WorkLocation?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkLocation?, WorkLocation?>,
              WorkLocation?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(seesCosts)
final seesCostsProvider = SeesCostsProvider._();

final class SeesCostsProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  SeesCostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seesCostsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seesCostsHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return seesCosts(ref);
  }
}

String _$seesCostsHash() => r'40eb3e53ae0e7fbc42eda392ec8a72b8d7bdf610';

/// Последний курс доллара организации: подсказка в приходе.

@ProviderFor(usdRate)
final usdRateProvider = UsdRateProvider._();

/// Последний курс доллара организации: подсказка в приходе.

final class UsdRateProvider
    extends $FunctionalProvider<AsyncValue<FxRate?>, FxRate?, Stream<FxRate?>>
    with $FutureModifier<FxRate?>, $StreamProvider<FxRate?> {
  /// Последний курс доллара организации: подсказка в приходе.
  UsdRateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'usdRateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usdRateHash();

  @$internal
  @override
  $StreamProviderElement<FxRate?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<FxRate?> create(Ref ref) {
    return usdRate(ref);
  }
}

String _$usdRateHash() => r'72edbd8fb144664a72084c92ede0c79eea420bcd';

@ProviderFor(serialUnit)
final serialUnitProvider = SerialUnitFamily._();

final class SerialUnitProvider
    extends
        $FunctionalProvider<
          AsyncValue<SerialUnit?>,
          SerialUnit?,
          Stream<SerialUnit?>
        >
    with $FutureModifier<SerialUnit?>, $StreamProvider<SerialUnit?> {
  SerialUnitProvider._({
    required SerialUnitFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'serialUnitProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serialUnitHash();

  @override
  String toString() {
    return r'serialUnitProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SerialUnit?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SerialUnit?> create(Ref ref) {
    final argument = this.argument as String;
    return serialUnit(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SerialUnitProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serialUnitHash() => r'3d5caacb911eaec4fdde65ec5868c95bade29b8a';

final class SerialUnitFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SerialUnit?>, String> {
  SerialUnitFamily._()
    : super(
        retry: null,
        name: r'serialUnitProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SerialUnitProvider call(String unitId) =>
      SerialUnitProvider._(argument: unitId, from: this);

  @override
  String toString() => r'serialUnitProvider';
}

/// Приход: серия сканов, строки, проведение.

@ProviderFor(ReceiptViewModel)
final receiptViewModelProvider = ReceiptViewModelProvider._();

/// Приход: серия сканов, строки, проведение.
final class ReceiptViewModelProvider
    extends $NotifierProvider<ReceiptViewModel, ReceiptState> {
  /// Приход: серия сканов, строки, проведение.
  ReceiptViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptViewModelHash();

  @$internal
  @override
  ReceiptViewModel create() => ReceiptViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptState>(value),
    );
  }
}

String _$receiptViewModelHash() => r'5617b77b7451eab58e5e1e5fcd86f35ef1846507';

/// Приход: серия сканов, строки, проведение.

abstract class _$ReceiptViewModel extends $Notifier<ReceiptState> {
  ReceiptState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReceiptState, ReceiptState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReceiptState, ReceiptState>,
              ReceiptState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(unitHistory)
final unitHistoryProvider = UnitHistoryFamily._();

final class UnitHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<UnitEvent>>,
          List<UnitEvent>,
          Stream<List<UnitEvent>>
        >
    with $FutureModifier<List<UnitEvent>>, $StreamProvider<List<UnitEvent>> {
  UnitHistoryProvider._({
    required UnitHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'unitHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unitHistoryHash();

  @override
  String toString() {
    return r'unitHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<UnitEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<UnitEvent>> create(Ref ref) {
    final argument = this.argument as String;
    return unitHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UnitHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unitHistoryHash() => r'0e4beedb197034f96c56700420de877e098c2758';

final class UnitHistoryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<UnitEvent>>, String> {
  UnitHistoryFamily._()
    : super(
        retry: null,
        name: r'unitHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UnitHistoryProvider call(String unitId) =>
      UnitHistoryProvider._(argument: unitId, from: this);

  @override
  String toString() => r'unitHistoryProvider';
}
