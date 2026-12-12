// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reportStats)
final reportStatsProvider = ReportStatsFamily._();

final class ReportStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SalesStats>,
          SalesStats,
          Stream<SalesStats>
        >
    with $FutureModifier<SalesStats>, $StreamProvider<SalesStats> {
  ReportStatsProvider._({
    required ReportStatsFamily super.from,
    required ReportPeriod super.argument,
  }) : super(
         retry: null,
         name: r'reportStatsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportStatsHash();

  @override
  String toString() {
    return r'reportStatsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SalesStats> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SalesStats> create(Ref ref) {
    final argument = this.argument as ReportPeriod;
    return reportStats(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReportStatsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportStatsHash() => r'89cccd54f5ce1ea36b34b525452cd5307d0b93d4';

final class ReportStatsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SalesStats>, ReportPeriod> {
  ReportStatsFamily._()
    : super(
        retry: null,
        name: r'reportStatsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ReportStatsProvider call(ReportPeriod period) =>
      ReportStatsProvider._(argument: period, from: this);

  @override
  String toString() => r'reportStatsProvider';
}

@ProviderFor(reportLeaders)
final reportLeadersProvider = ReportLeadersFamily._();

final class ReportLeadersProvider
    extends
        $FunctionalProvider<
          AsyncValue<SalesLeaders>,
          SalesLeaders,
          Stream<SalesLeaders>
        >
    with $FutureModifier<SalesLeaders>, $StreamProvider<SalesLeaders> {
  ReportLeadersProvider._({
    required ReportLeadersFamily super.from,
    required ReportPeriod super.argument,
  }) : super(
         retry: null,
         name: r'reportLeadersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportLeadersHash();

  @override
  String toString() {
    return r'reportLeadersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SalesLeaders> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SalesLeaders> create(Ref ref) {
    final argument = this.argument as ReportPeriod;
    return reportLeaders(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReportLeadersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportLeadersHash() => r'81f9384e76b33e5267195dcd36346cf949a8eb68';

final class ReportLeadersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SalesLeaders>, ReportPeriod> {
  ReportLeadersFamily._()
    : super(
        retry: null,
        name: r'reportLeadersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ReportLeadersProvider call(ReportPeriod period) =>
      ReportLeadersProvider._(argument: period, from: this);

  @override
  String toString() => r'reportLeadersProvider';
}

/// Свой период: [days] дней с [from].

@ProviderFor(rangeStats)
final rangeStatsProvider = RangeStatsFamily._();

/// Свой период: [days] дней с [from].

final class RangeStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<SalesStats>,
          SalesStats,
          Stream<SalesStats>
        >
    with $FutureModifier<SalesStats>, $StreamProvider<SalesStats> {
  /// Свой период: [days] дней с [from].
  RangeStatsProvider._({
    required RangeStatsFamily super.from,
    required (DateTime, int) super.argument,
  }) : super(
         retry: null,
         name: r'rangeStatsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rangeStatsHash();

  @override
  String toString() {
    return r'rangeStatsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<SalesStats> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SalesStats> create(Ref ref) {
    final argument = this.argument as (DateTime, int);
    return rangeStats(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RangeStatsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rangeStatsHash() => r'75392d7b76c3164eba04a243553f96976f8bf789';

/// Свой период: [days] дней с [from].

final class RangeStatsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SalesStats>, (DateTime, int)> {
  RangeStatsFamily._()
    : super(
        retry: null,
        name: r'rangeStatsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Свой период: [days] дней с [from].

  RangeStatsProvider call(DateTime from, int days) =>
      RangeStatsProvider._(argument: (from, days), from: this);

  @override
  String toString() => r'rangeStatsProvider';
}

@ProviderFor(rangeLeaders)
final rangeLeadersProvider = RangeLeadersFamily._();

final class RangeLeadersProvider
    extends
        $FunctionalProvider<
          AsyncValue<SalesLeaders>,
          SalesLeaders,
          Stream<SalesLeaders>
        >
    with $FutureModifier<SalesLeaders>, $StreamProvider<SalesLeaders> {
  RangeLeadersProvider._({
    required RangeLeadersFamily super.from,
    required (DateTime, int) super.argument,
  }) : super(
         retry: null,
         name: r'rangeLeadersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rangeLeadersHash();

  @override
  String toString() {
    return r'rangeLeadersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<SalesLeaders> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SalesLeaders> create(Ref ref) {
    final argument = this.argument as (DateTime, int);
    return rangeLeaders(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RangeLeadersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rangeLeadersHash() => r'04b0ab657baf34eb3e3e87027b2a67ff7b76b986';

final class RangeLeadersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SalesLeaders>, (DateTime, int)> {
  RangeLeadersFamily._()
    : super(
        retry: null,
        name: r'rangeLeadersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RangeLeadersProvider call(DateTime from, int days) =>
      RangeLeadersProvider._(argument: (from, days), from: this);

  @override
  String toString() => r'rangeLeadersProvider';
}
