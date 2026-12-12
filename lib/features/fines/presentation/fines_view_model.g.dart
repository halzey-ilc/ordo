// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fines_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Штрафы с первого числа: столько же считает владелец в конце месяца.

@ProviderFor(monthFines)
final monthFinesProvider = MonthFinesProvider._();

/// Штрафы с первого числа: столько же считает владелец в конце месяца.

final class MonthFinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Fine>>,
          List<Fine>,
          Stream<List<Fine>>
        >
    with $FutureModifier<List<Fine>>, $StreamProvider<List<Fine>> {
  /// Штрафы с первого числа: столько же считает владелец в конце месяца.
  MonthFinesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'monthFinesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$monthFinesHash();

  @$internal
  @override
  $StreamProviderElement<List<Fine>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Fine>> create(Ref ref) {
    return monthFines(ref);
  }
}

String _$monthFinesHash() => r'a5f9f0f532b6b91d738698c12f89a12c4e0bb81f';
