// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'torg_desk.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Следит за Торгом, пока приложение открыто: спрашивает сервер и решает,
/// о чём сказать продавцу.

@ProviderFor(TorgDesk)
final torgDeskProvider = TorgDeskProvider._();

/// Следит за Торгом, пока приложение открыто: спрашивает сервер и решает,
/// о чём сказать продавцу.
final class TorgDeskProvider
    extends $NotifierProvider<TorgDesk, TorgDeskState> {
  /// Следит за Торгом, пока приложение открыто: спрашивает сервер и решает,
  /// о чём сказать продавцу.
  TorgDeskProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'torgDeskProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$torgDeskHash();

  @$internal
  @override
  TorgDesk create() => TorgDesk();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TorgDeskState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TorgDeskState>(value),
    );
  }
}

String _$torgDeskHash() => r'8ade463268863eb1510d8e4247551a8642c1aeee';

/// Следит за Торгом, пока приложение открыто: спрашивает сервер и решает,
/// о чём сказать продавцу.

abstract class _$TorgDesk extends $Notifier<TorgDeskState> {
  TorgDeskState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TorgDeskState, TorgDeskState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TorgDeskState, TorgDeskState>,
              TorgDeskState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
