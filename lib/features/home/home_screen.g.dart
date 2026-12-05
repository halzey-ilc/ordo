// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Итоги за сегодня (`week == false`) или за 7 дней.

@ProviderFor(homeStats)
final homeStatsProvider = HomeStatsFamily._();

/// Итоги за сегодня (`week == false`) или за 7 дней.

final class HomeStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SalesStats>,
          SalesStats,
          Stream<SalesStats>
        >
    with $FutureModifier<SalesStats>, $StreamProvider<SalesStats> {
  /// Итоги за сегодня (`week == false`) или за 7 дней.
  HomeStatsProvider._({
    required HomeStatsFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'homeStatsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$homeStatsHash();

  @override
  String toString() {
    return r'homeStatsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SalesStats> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SalesStats> create(Ref ref) {
    final argument = this.argument as bool;
    return homeStats(ref, week: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HomeStatsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$homeStatsHash() => r'6c7518d91180625bfbea959629adafe6e511afb2';

/// Итоги за сегодня (`week == false`) или за 7 дней.

final class HomeStatsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SalesStats>, bool> {
  HomeStatsFamily._()
    : super(
        retry: null,
        name: r'homeStatsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Итоги за сегодня (`week == false`) или за 7 дней.

  HomeStatsProvider call({required bool week}) =>
      HomeStatsProvider._(argument: week, from: this);

  @override
  String toString() => r'homeStatsProvider';
}

@ProviderFor(shiftAlerts)
final shiftAlertsProvider = ShiftAlertsProvider._();

final class ShiftAlertsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShiftAlert>>,
          List<ShiftAlert>,
          Stream<List<ShiftAlert>>
        >
    with $FutureModifier<List<ShiftAlert>>, $StreamProvider<List<ShiftAlert>> {
  ShiftAlertsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shiftAlertsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shiftAlertsHash();

  @$internal
  @override
  $StreamProviderElement<List<ShiftAlert>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ShiftAlert>> create(Ref ref) {
    return shiftAlerts(ref);
  }
}

String _$shiftAlertsHash() => r'5d4d92ed0994bee06eb109736b22a0ecbd6609c4';
