// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_receipt_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Приход по фото коробки: телефон читает наклейку сам, без интернета.

@ProviderFor(PhotoReceiptViewModel)
final photoReceiptViewModelProvider = PhotoReceiptViewModelProvider._();

/// Приход по фото коробки: телефон читает наклейку сам, без интернета.
final class PhotoReceiptViewModelProvider
    extends $NotifierProvider<PhotoReceiptViewModel, PhotoReceiptState> {
  /// Приход по фото коробки: телефон читает наклейку сам, без интернета.
  PhotoReceiptViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoReceiptViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoReceiptViewModelHash();

  @$internal
  @override
  PhotoReceiptViewModel create() => PhotoReceiptViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoReceiptState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoReceiptState>(value),
    );
  }
}

String _$photoReceiptViewModelHash() =>
    r'14d9a14696f396718e12f4d11ef8e6254d22ac26';

/// Приход по фото коробки: телефон читает наклейку сам, без интернета.

abstract class _$PhotoReceiptViewModel extends $Notifier<PhotoReceiptState> {
  PhotoReceiptState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PhotoReceiptState, PhotoReceiptState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PhotoReceiptState, PhotoReceiptState>,
              PhotoReceiptState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
