// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myMembership)
final myMembershipProvider = MyMembershipProvider._();

final class MyMembershipProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyMembership?>,
          MyMembership?,
          Stream<MyMembership?>
        >
    with $FutureModifier<MyMembership?>, $StreamProvider<MyMembership?> {
  MyMembershipProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myMembershipProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myMembershipHash();

  @$internal
  @override
  $StreamProviderElement<MyMembership?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<MyMembership?> create(Ref ref) {
    return myMembership(ref);
  }
}

String _$myMembershipHash() => r'857dfe4d249b5c4367e5124adc0942cc646e7f41';

@ProviderFor(teamMembers)
final teamMembersProvider = TeamMembersFamily._();

final class TeamMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TeamMember>>,
          List<TeamMember>,
          Stream<List<TeamMember>>
        >
    with $FutureModifier<List<TeamMember>>, $StreamProvider<List<TeamMember>> {
  TeamMembersProvider._({
    required TeamMembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'teamMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$teamMembersHash();

  @override
  String toString() {
    return r'teamMembersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TeamMember>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TeamMember>> create(Ref ref) {
    final argument = this.argument as String;
    return teamMembers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TeamMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$teamMembersHash() => r'ee8e6ff1c72b9d4bfd521c22e04d5849d0477664';

final class TeamMembersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TeamMember>>, String> {
  TeamMembersFamily._()
    : super(
        retry: null,
        name: r'teamMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TeamMembersProvider call(String orgId) =>
      TeamMembersProvider._(argument: orgId, from: this);

  @override
  String toString() => r'teamMembersProvider';
}

@ProviderFor(shopLocations)
final shopLocationsProvider = ShopLocationsFamily._();

final class ShopLocationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShopLocation>>,
          List<ShopLocation>,
          Stream<List<ShopLocation>>
        >
    with
        $FutureModifier<List<ShopLocation>>,
        $StreamProvider<List<ShopLocation>> {
  ShopLocationsProvider._({
    required ShopLocationsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopLocationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopLocationsHash();

  @override
  String toString() {
    return r'shopLocationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ShopLocation>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ShopLocation>> create(Ref ref) {
    final argument = this.argument as String;
    return shopLocations(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShopLocationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopLocationsHash() => r'00f98fa9eb06d223c02277bddef6d8a31cf0967c';

final class ShopLocationsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ShopLocation>>, String> {
  ShopLocationsFamily._()
    : super(
        retry: null,
        name: r'shopLocationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ShopLocationsProvider call(String orgId) =>
      ShopLocationsProvider._(argument: orgId, from: this);

  @override
  String toString() => r'shopLocationsProvider';
}

/// Создание приглашения в листе «Пригласить сотрудника».

@ProviderFor(InviteViewModel)
final inviteViewModelProvider = InviteViewModelProvider._();

/// Создание приглашения в листе «Пригласить сотрудника».
final class InviteViewModelProvider
    extends $NotifierProvider<InviteViewModel, InviteState> {
  /// Создание приглашения в листе «Пригласить сотрудника».
  InviteViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inviteViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inviteViewModelHash();

  @$internal
  @override
  InviteViewModel create() => InviteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InviteState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InviteState>(value),
    );
  }
}

String _$inviteViewModelHash() => r'582d9aa2df05883188581475313d8b0bf529943d';

/// Создание приглашения в листе «Пригласить сотрудника».

abstract class _$InviteViewModel extends $Notifier<InviteState> {
  InviteState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InviteState, InviteState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InviteState, InviteState>,
              InviteState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Вступление в магазин по коду приглашения.

@ProviderFor(JoinViewModel)
final joinViewModelProvider = JoinViewModelProvider._();

/// Вступление в магазин по коду приглашения.
final class JoinViewModelProvider
    extends $NotifierProvider<JoinViewModel, JoinState> {
  /// Вступление в магазин по коду приглашения.
  JoinViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'joinViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$joinViewModelHash();

  @$internal
  @override
  JoinViewModel create() => JoinViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JoinState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JoinState>(value),
    );
  }
}

String _$joinViewModelHash() => r'6dfd9c7899397bafbc8b4bc195974ef86870673c';

/// Вступление в магазин по коду приглашения.

abstract class _$JoinViewModel extends $Notifier<JoinState> {
  JoinState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<JoinState, JoinState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<JoinState, JoinState>,
              JoinState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
