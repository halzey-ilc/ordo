// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Открытые долги и рассрочки покупателей.

@ProviderFor(openDebts)
final openDebtsProvider = OpenDebtsProvider._();

/// Открытые долги и рассрочки покупателей.

final class OpenDebtsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DebtSummary>>,
          List<DebtSummary>,
          Stream<List<DebtSummary>>
        >
    with
        $FutureModifier<List<DebtSummary>>,
        $StreamProvider<List<DebtSummary>> {
  /// Открытые долги и рассрочки покупателей.
  OpenDebtsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openDebtsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openDebtsHash();

  @$internal
  @override
  $StreamProviderElement<List<DebtSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DebtSummary>> create(Ref ref) {
    return openDebts(ref);
  }
}

String _$openDebtsHash() => r'c731e07c5aa0ee784fe1e0f242c478feb5bbf0fd';

/// Движение денег всего магазина за период.

@ProviderFor(moneyFlow)
final moneyFlowProvider = MoneyFlowFamily._();

/// Движение денег всего магазина за период.

final class MoneyFlowProvider
    extends
        $FunctionalProvider<AsyncValue<MoneyFlow>, MoneyFlow, Stream<MoneyFlow>>
    with $FutureModifier<MoneyFlow>, $StreamProvider<MoneyFlow> {
  /// Движение денег всего магазина за период.
  MoneyFlowProvider._({
    required MoneyFlowFamily super.from,
    required MoneyPeriod super.argument,
  }) : super(
         retry: null,
         name: r'moneyFlowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$moneyFlowHash();

  @override
  String toString() {
    return r'moneyFlowProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<MoneyFlow> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<MoneyFlow> create(Ref ref) {
    final argument = this.argument as MoneyPeriod;
    return moneyFlow(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MoneyFlowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$moneyFlowHash() => r'eea6db24f5177710d3232bccaade3f8f2c62ce87';

/// Движение денег всего магазина за период.

final class MoneyFlowFamily extends $Family
    with $FunctionalFamilyOverride<Stream<MoneyFlow>, MoneyPeriod> {
  MoneyFlowFamily._()
    : super(
        retry: null,
        name: r'moneyFlowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Движение денег всего магазина за период.

  MoneyFlowProvider call(MoneyPeriod period) =>
      MoneyFlowProvider._(argument: period, from: this);

  @override
  String toString() => r'moneyFlowProvider';
}

@ProviderFor(debtPayments)
final debtPaymentsProvider = DebtPaymentsFamily._();

final class DebtPaymentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DebtPayment>>,
          List<DebtPayment>,
          Stream<List<DebtPayment>>
        >
    with
        $FutureModifier<List<DebtPayment>>,
        $StreamProvider<List<DebtPayment>> {
  DebtPaymentsProvider._({
    required DebtPaymentsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'debtPaymentsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$debtPaymentsHash();

  @override
  String toString() {
    return r'debtPaymentsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<DebtPayment>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DebtPayment>> create(Ref ref) {
    final argument = this.argument as String;
    return debtPayments(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DebtPaymentsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$debtPaymentsHash() => r'41d0273df74befd80f5db81d7c104bb7a92dbeaa';

final class DebtPaymentsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<DebtPayment>>, String> {
  DebtPaymentsFamily._()
    : super(
        retry: null,
        name: r'debtPaymentsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DebtPaymentsProvider call(String debtId) =>
      DebtPaymentsProvider._(argument: debtId, from: this);

  @override
  String toString() => r'debtPaymentsProvider';
}
