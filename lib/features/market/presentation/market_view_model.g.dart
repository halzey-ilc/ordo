// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Поиск по витринам. Пустой запрос — всё, что есть.

@ProviderFor(marketSearch)
final marketSearchProvider = MarketSearchFamily._();

/// Поиск по витринам. Пустой запрос — всё, что есть.

final class MarketSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MarketOffer>>,
          List<MarketOffer>,
          FutureOr<List<MarketOffer>>
        >
    with
        $FutureModifier<List<MarketOffer>>,
        $FutureProvider<List<MarketOffer>> {
  /// Поиск по витринам. Пустой запрос — всё, что есть.
  MarketSearchProvider._({
    required MarketSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'marketSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$marketSearchHash();

  @override
  String toString() {
    return r'marketSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<MarketOffer>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MarketOffer>> create(Ref ref) {
    final argument = this.argument as String;
    return marketSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MarketSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$marketSearchHash() => r'f953cbba217be7917cfc20297ec9da024869afb6';

/// Поиск по витринам. Пустой запрос — всё, что есть.

final class MarketSearchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<MarketOffer>>, String> {
  MarketSearchFamily._()
    : super(
        retry: null,
        name: r'marketSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Поиск по витринам. Пустой запрос — всё, что есть.

  MarketSearchProvider call(String query) =>
      MarketSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'marketSearchProvider';
}

@ProviderFor(shopShowcase)
final shopShowcaseProvider = ShopShowcaseFamily._();

final class ShopShowcaseProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MarketOffer>>,
          List<MarketOffer>,
          FutureOr<List<MarketOffer>>
        >
    with
        $FutureModifier<List<MarketOffer>>,
        $FutureProvider<List<MarketOffer>> {
  ShopShowcaseProvider._({
    required ShopShowcaseFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopShowcaseProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopShowcaseHash();

  @override
  String toString() {
    return r'shopShowcaseProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<MarketOffer>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MarketOffer>> create(Ref ref) {
    final argument = this.argument as String;
    return shopShowcase(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShopShowcaseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopShowcaseHash() => r'6e827643b328f03ae3f1b8223cb094da3973ce31';

final class ShopShowcaseFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<MarketOffer>>, String> {
  ShopShowcaseFamily._()
    : super(
        retry: null,
        name: r'shopShowcaseProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ShopShowcaseProvider call(String orgId) =>
      ShopShowcaseProvider._(argument: orgId, from: this);

  @override
  String toString() => r'shopShowcaseProvider';
}

@ProviderFor(myOrders)
final myOrdersProvider = MyOrdersProvider._();

final class MyOrdersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MarketOrder>>,
          List<MarketOrder>,
          FutureOr<List<MarketOrder>>
        >
    with
        $FutureModifier<List<MarketOrder>>,
        $FutureProvider<List<MarketOrder>> {
  MyOrdersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myOrdersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myOrdersHash();

  @$internal
  @override
  $FutureProviderElement<List<MarketOrder>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MarketOrder>> create(Ref ref) {
    return myOrders(ref);
  }
}

String _$myOrdersHash() => r'941cda7a9fd7f84d50c71bb6155444bff1118f88';

@ProviderFor(myRequests)
final myRequestsProvider = MyRequestsProvider._();

final class MyRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TorgRequest>>,
          List<TorgRequest>,
          FutureOr<List<TorgRequest>>
        >
    with
        $FutureModifier<List<TorgRequest>>,
        $FutureProvider<List<TorgRequest>> {
  MyRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myRequestsHash();

  @$internal
  @override
  $FutureProviderElement<List<TorgRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<TorgRequest>> create(Ref ref) {
    return myRequests(ref);
  }
}

String _$myRequestsHash() => r'4d8acbbd806099dce210efcc973d38f6ee3c8adc';

@ProviderFor(shopOrders)
final shopOrdersProvider = ShopOrdersFamily._();

final class ShopOrdersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShopOrder>>,
          List<ShopOrder>,
          FutureOr<List<ShopOrder>>
        >
    with $FutureModifier<List<ShopOrder>>, $FutureProvider<List<ShopOrder>> {
  ShopOrdersProvider._({
    required ShopOrdersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopOrdersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopOrdersHash();

  @override
  String toString() {
    return r'shopOrdersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ShopOrder>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ShopOrder>> create(Ref ref) {
    final argument = this.argument as String;
    return shopOrders(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShopOrdersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopOrdersHash() => r'af1330e108535884f62712e86b954239ff7b5fec';

final class ShopOrdersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ShopOrder>>, String> {
  ShopOrdersFamily._()
    : super(
        retry: null,
        name: r'shopOrdersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ShopOrdersProvider call(String orgId) =>
      ShopOrdersProvider._(argument: orgId, from: this);

  @override
  String toString() => r'shopOrdersProvider';
}

@ProviderFor(shopRequests)
final shopRequestsProvider = ShopRequestsFamily._();

final class ShopRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShopRequest>>,
          List<ShopRequest>,
          FutureOr<List<ShopRequest>>
        >
    with
        $FutureModifier<List<ShopRequest>>,
        $FutureProvider<List<ShopRequest>> {
  ShopRequestsProvider._({
    required ShopRequestsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopRequestsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopRequestsHash();

  @override
  String toString() {
    return r'shopRequestsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ShopRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ShopRequest>> create(Ref ref) {
    final argument = this.argument as String;
    return shopRequests(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShopRequestsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopRequestsHash() => r'575d042707c27f563e4cc81f61d0fb7f5ed925bb';

final class ShopRequestsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ShopRequest>>, String> {
  ShopRequestsFamily._()
    : super(
        retry: null,
        name: r'shopRequestsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ShopRequestsProvider call(String orgId) =>
      ShopRequestsProvider._(argument: orgId, from: this);

  @override
  String toString() => r'shopRequestsProvider';
}

@ProviderFor(marketSettings)
final marketSettingsProvider = MarketSettingsFamily._();

final class MarketSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<MarketSettings>,
          MarketSettings,
          FutureOr<MarketSettings>
        >
    with $FutureModifier<MarketSettings>, $FutureProvider<MarketSettings> {
  MarketSettingsProvider._({
    required MarketSettingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'marketSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$marketSettingsHash();

  @override
  String toString() {
    return r'marketSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MarketSettings> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MarketSettings> create(Ref ref) {
    final argument = this.argument as String;
    return marketSettings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MarketSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$marketSettingsHash() => r'291519f54bac8c8bc1e5143d514a81a158e80dfb';

final class MarketSettingsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MarketSettings>, String> {
  MarketSettingsFamily._()
    : super(
        retry: null,
        name: r'marketSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MarketSettingsProvider call(String orgId) =>
      MarketSettingsProvider._(argument: orgId, from: this);

  @override
  String toString() => r'marketSettingsProvider';
}
