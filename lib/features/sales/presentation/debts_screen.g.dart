// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debts_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(openDebts)
final openDebtsProvider = OpenDebtsProvider._();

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
