// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_start.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Выбор владельца на последнем шаге регистрации. Экран регистрации
/// закрывается раньше, чем приходит магазин, поэтому выбор живёт отдельно
/// и забирается один раз, когда открылись вкладки.

@ProviderFor(ShopStartRequest)
final shopStartRequestProvider = ShopStartRequestProvider._();

/// Выбор владельца на последнем шаге регистрации. Экран регистрации
/// закрывается раньше, чем приходит магазин, поэтому выбор живёт отдельно
/// и забирается один раз, когда открылись вкладки.
final class ShopStartRequestProvider
    extends $NotifierProvider<ShopStartRequest, ShopStart?> {
  /// Выбор владельца на последнем шаге регистрации. Экран регистрации
  /// закрывается раньше, чем приходит магазин, поэтому выбор живёт отдельно
  /// и забирается один раз, когда открылись вкладки.
  ShopStartRequestProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shopStartRequestProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shopStartRequestHash();

  @$internal
  @override
  ShopStartRequest create() => ShopStartRequest();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShopStart? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShopStart?>(value),
    );
  }
}

String _$shopStartRequestHash() => r'3ac214a389220330a584676c21369c82f6f06210';

/// Выбор владельца на последнем шаге регистрации. Экран регистрации
/// закрывается раньше, чем приходит магазин, поэтому выбор живёт отдельно
/// и забирается один раз, когда открылись вкладки.

abstract class _$ShopStartRequest extends $Notifier<ShopStart?> {
  ShopStart? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ShopStart?, ShopStart?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ShopStart?, ShopStart?>,
              ShopStart?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
