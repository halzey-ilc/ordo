// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shift_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Открытая смена текущей точки.

@ProviderFor(currentShift)
final currentShiftProvider = CurrentShiftProvider._();

/// Открытая смена текущей точки.

final class CurrentShiftProvider
    extends $FunctionalProvider<AsyncValue<Shift?>, Shift?, Stream<Shift?>>
    with $FutureModifier<Shift?>, $StreamProvider<Shift?> {
  /// Открытая смена текущей точки.
  CurrentShiftProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentShiftProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentShiftHash();

  @$internal
  @override
  $StreamProviderElement<Shift?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Shift?> create(Ref ref) {
    return currentShift(ref);
  }
}

String _$currentShiftHash() => r'995cec21731dc669b9d1000e94aa3f7221da06f4';

@ProviderFor(shiftSummary)
final shiftSummaryProvider = ShiftSummaryFamily._();

final class ShiftSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ShiftSummary>,
          ShiftSummary,
          Stream<ShiftSummary>
        >
    with $FutureModifier<ShiftSummary>, $StreamProvider<ShiftSummary> {
  ShiftSummaryProvider._({
    required ShiftSummaryFamily super.from,
    required Shift super.argument,
  }) : super(
         retry: null,
         name: r'shiftSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shiftSummaryHash();

  @override
  String toString() {
    return r'shiftSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ShiftSummary> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ShiftSummary> create(Ref ref) {
    final argument = this.argument as Shift;
    return shiftSummary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShiftSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shiftSummaryHash() => r'c62bc6a36f698fe62d193348fee3789674cee206';

final class ShiftSummaryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ShiftSummary>, Shift> {
  ShiftSummaryFamily._()
    : super(
        retry: null,
        name: r'shiftSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ShiftSummaryProvider call(Shift shift) =>
      ShiftSummaryProvider._(argument: shift, from: this);

  @override
  String toString() => r'shiftSummaryProvider';
}

/// Чеки точки за последние [days] дней.

@ProviderFor(salesHistory)
final salesHistoryProvider = SalesHistoryFamily._();

/// Чеки точки за последние [days] дней.

final class SalesHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SaleRecord>>,
          List<SaleRecord>,
          Stream<List<SaleRecord>>
        >
    with $FutureModifier<List<SaleRecord>>, $StreamProvider<List<SaleRecord>> {
  /// Чеки точки за последние [days] дней.
  SalesHistoryProvider._({
    required SalesHistoryFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'salesHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$salesHistoryHash();

  @override
  String toString() {
    return r'salesHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<SaleRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SaleRecord>> create(Ref ref) {
    final argument = this.argument as int;
    return salesHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SalesHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$salesHistoryHash() => r'cb7f783369df7d2fe06bee0023c9b2aacec7777a';

/// Чеки точки за последние [days] дней.

final class SalesHistoryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<SaleRecord>>, int> {
  SalesHistoryFamily._()
    : super(
        retry: null,
        name: r'salesHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Чеки точки за последние [days] дней.

  SalesHistoryProvider call(int days) =>
      SalesHistoryProvider._(argument: days, from: this);

  @override
  String toString() => r'salesHistoryProvider';
}

/// Один чек по id: открывается из истории, сколько бы ему ни было.

@ProviderFor(saleRecord)
final saleRecordProvider = SaleRecordFamily._();

/// Один чек по id: открывается из истории, сколько бы ему ни было.

final class SaleRecordProvider
    extends
        $FunctionalProvider<
          AsyncValue<SaleRecord?>,
          SaleRecord?,
          Stream<SaleRecord?>
        >
    with $FutureModifier<SaleRecord?>, $StreamProvider<SaleRecord?> {
  /// Один чек по id: открывается из истории, сколько бы ему ни было.
  SaleRecordProvider._({
    required SaleRecordFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'saleRecordProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$saleRecordHash();

  @override
  String toString() {
    return r'saleRecordProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SaleRecord?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SaleRecord?> create(Ref ref) {
    final argument = this.argument as String;
    return saleRecord(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SaleRecordProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$saleRecordHash() => r'cd7ad0a4a40cc5a1b16fe7399295721a36bdaa26';

/// Один чек по id: открывается из истории, сколько бы ему ни было.

final class SaleRecordFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SaleRecord?>, String> {
  SaleRecordFamily._()
    : super(
        retry: null,
        name: r'saleRecordProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Один чек по id: открывается из истории, сколько бы ему ни было.

  SaleRecordProvider call(String id) =>
      SaleRecordProvider._(argument: id, from: this);

  @override
  String toString() => r'saleRecordProvider';
}

/// Расходы за последние 30 дней.

@ProviderFor(recentExpenses)
final recentExpensesProvider = RecentExpensesProvider._();

/// Расходы за последние 30 дней.

final class RecentExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          Stream<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $StreamProvider<List<Expense>> {
  /// Расходы за последние 30 дней.
  RecentExpensesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentExpensesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentExpensesHash();

  @$internal
  @override
  $StreamProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Expense>> create(Ref ref) {
    return recentExpenses(ref);
  }
}

String _$recentExpensesHash() => r'0570bace53d7fd641ccc0c5fbf624aa7283cff74';
