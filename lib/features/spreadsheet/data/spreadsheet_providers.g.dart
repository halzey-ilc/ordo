// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spreadsheet_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(spreadsheetService)
final spreadsheetServiceProvider = SpreadsheetServiceProvider._();

final class SpreadsheetServiceProvider
    extends
        $FunctionalProvider<
          SpreadsheetService,
          SpreadsheetService,
          SpreadsheetService
        >
    with $Provider<SpreadsheetService> {
  SpreadsheetServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'spreadsheetServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$spreadsheetServiceHash();

  @$internal
  @override
  $ProviderElement<SpreadsheetService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SpreadsheetService create(Ref ref) {
    return spreadsheetService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpreadsheetService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpreadsheetService>(value),
    );
  }
}

String _$spreadsheetServiceHash() =>
    r'702fa853f2768cdf4767980ecebf48d0759ad25b';
