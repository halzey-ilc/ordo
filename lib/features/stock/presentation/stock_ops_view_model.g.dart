// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_ops_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(isManager)
final isManagerProvider = IsManagerProvider._();

final class IsManagerProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  IsManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isManagerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isManagerHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return isManager(ref);
  }
}

String _$isManagerHash() => r'63aee6e25642435ffc68880c17af128ad4455f18';

@ProviderFor(orgLocations)
final orgLocationsProvider = OrgLocationsProvider._();

final class OrgLocationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkLocation>>,
          List<WorkLocation>,
          Stream<List<WorkLocation>>
        >
    with
        $FutureModifier<List<WorkLocation>>,
        $StreamProvider<List<WorkLocation>> {
  OrgLocationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'orgLocationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$orgLocationsHash();

  @$internal
  @override
  $StreamProviderElement<List<WorkLocation>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WorkLocation>> create(Ref ref) {
    return orgLocations(ref);
  }
}

String _$orgLocationsHash() => r'43b35bc337e77b3ac45c04bf971e6bd5798b1f5b';

@ProviderFor(incomingTransfers)
final incomingTransfersProvider = IncomingTransfersProvider._();

final class IncomingTransfersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<IncomingTransfer>>,
          List<IncomingTransfer>,
          Stream<List<IncomingTransfer>>
        >
    with
        $FutureModifier<List<IncomingTransfer>>,
        $StreamProvider<List<IncomingTransfer>> {
  IncomingTransfersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingTransfersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingTransfersHash();

  @$internal
  @override
  $StreamProviderElement<List<IncomingTransfer>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<IncomingTransfer>> create(Ref ref) {
    return incomingTransfers(ref);
  }
}

String _$incomingTransfersHash() => r'24e85cb33b8636d00756d73687882ba78f0c696b';
