// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'torg_strip.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TorgFold)
final torgFoldProvider = TorgFoldProvider._();

final class TorgFoldProvider
    extends $NotifierProvider<TorgFold, TorgFoldState> {
  TorgFoldProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'torgFoldProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$torgFoldHash();

  @$internal
  @override
  TorgFold create() => TorgFold();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TorgFoldState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TorgFoldState>(value),
    );
  }
}

String _$torgFoldHash() => r'3bc61b31bbf3eccea271115043c8b84826aeb1b2';

abstract class _$TorgFold extends $Notifier<TorgFoldState> {
  TorgFoldState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TorgFoldState, TorgFoldState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TorgFoldState, TorgFoldState>,
              TorgFoldState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
