// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goods_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Форма «Товар вручную»: подсказывает из каталога, заводит новый товар и
/// отдаёт готовую строку прихода.

@ProviderFor(GoodsFormViewModel)
final goodsFormViewModelProvider = GoodsFormViewModelProvider._();

/// Форма «Товар вручную»: подсказывает из каталога, заводит новый товар и
/// отдаёт готовую строку прихода.
final class GoodsFormViewModelProvider
    extends $NotifierProvider<GoodsFormViewModel, GoodsFormState> {
  /// Форма «Товар вручную»: подсказывает из каталога, заводит новый товар и
  /// отдаёт готовую строку прихода.
  GoodsFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goodsFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goodsFormViewModelHash();

  @$internal
  @override
  GoodsFormViewModel create() => GoodsFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoodsFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoodsFormState>(value),
    );
  }
}

String _$goodsFormViewModelHash() =>
    r'e00bfa71cc431af90824e2855557853a75d9e743';

/// Форма «Товар вручную»: подсказывает из каталога, заводит новый товар и
/// отдаёт готовую строку прихода.

abstract class _$GoodsFormViewModel extends $Notifier<GoodsFormState> {
  GoodsFormState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GoodsFormState, GoodsFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GoodsFormState, GoodsFormState>,
              GoodsFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
