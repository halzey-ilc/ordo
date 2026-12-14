// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assistant_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(assistantIntroRepository)
final assistantIntroRepositoryProvider = AssistantIntroRepositoryProvider._();

final class AssistantIntroRepositoryProvider
    extends
        $FunctionalProvider<
          AssistantIntroRepository,
          AssistantIntroRepository,
          AssistantIntroRepository
        >
    with $Provider<AssistantIntroRepository> {
  AssistantIntroRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'assistantIntroRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$assistantIntroRepositoryHash();

  @$internal
  @override
  $ProviderElement<AssistantIntroRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AssistantIntroRepository create(Ref ref) {
    return assistantIntroRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AssistantIntroRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AssistantIntroRepository>(value),
    );
  }
}

String _$assistantIntroRepositoryHash() =>
    r'c7ec9203336eca014175c2c3986495f63f8827be';

@ProviderFor(runAssistantTask)
final runAssistantTaskProvider = RunAssistantTaskProvider._();

final class RunAssistantTaskProvider
    extends
        $FunctionalProvider<
          RunAssistantTask,
          RunAssistantTask,
          RunAssistantTask
        >
    with $Provider<RunAssistantTask> {
  RunAssistantTaskProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'runAssistantTaskProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$runAssistantTaskHash();

  @$internal
  @override
  $ProviderElement<RunAssistantTask> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RunAssistantTask create(Ref ref) {
    return runAssistantTask(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RunAssistantTask value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RunAssistantTask>(value),
    );
  }
}

String _$runAssistantTaskHash() => r'f57b247541e9c53025383bbb1075a6e6ad8c954d';

@ProviderFor(speechInput)
final speechInputProvider = SpeechInputProvider._();

final class SpeechInputProvider
    extends $FunctionalProvider<SpeechInput, SpeechInput, SpeechInput>
    with $Provider<SpeechInput> {
  SpeechInputProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speechInputProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speechInputHash();

  @$internal
  @override
  $ProviderElement<SpeechInput> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SpeechInput create(Ref ref) {
    return speechInput(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeechInput value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeechInput>(value),
    );
  }
}

String _$speechInputHash() => r'1a7a0d39f0644a217e9198a0bd106dbe645b916c';

/// «Турбо» или «Обычный»: выбор помнит телефон.

@ProviderFor(AssistantTurbo)
final assistantTurboProvider = AssistantTurboProvider._();

/// «Турбо» или «Обычный»: выбор помнит телефон.
final class AssistantTurboProvider
    extends $NotifierProvider<AssistantTurbo, bool> {
  /// «Турбо» или «Обычный»: выбор помнит телефон.
  AssistantTurboProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'assistantTurboProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$assistantTurboHash();

  @$internal
  @override
  AssistantTurbo create() => AssistantTurbo();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$assistantTurboHash() => r'e071f9a9a17141e8ed2a310fd15080fd6d603e9b';

/// «Турбо» или «Обычный»: выбор помнит телефон.

abstract class _$AssistantTurbo extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// С чем встретить: имя, касса и заказ, который пора сделать.

@ProviderFor(assistantBriefing)
final assistantBriefingProvider = AssistantBriefingProvider._();

/// С чем встретить: имя, касса и заказ, который пора сделать.

final class AssistantBriefingProvider
    extends
        $FunctionalProvider<
          AsyncValue<AssistantBriefing>,
          AssistantBriefing,
          FutureOr<AssistantBriefing>
        >
    with
        $FutureModifier<AssistantBriefing>,
        $FutureProvider<AssistantBriefing> {
  /// С чем встретить: имя, касса и заказ, который пора сделать.
  AssistantBriefingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'assistantBriefingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$assistantBriefingHash();

  @$internal
  @override
  $FutureProviderElement<AssistantBriefing> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AssistantBriefing> create(Ref ref) {
    return assistantBriefing(ref);
  }
}

String _$assistantBriefingHash() => r'9752ab902dc454542bd64f9093f9f5731013b682';

@ProviderFor(AssistantViewModel)
final assistantViewModelProvider = AssistantViewModelProvider._();

final class AssistantViewModelProvider
    extends $NotifierProvider<AssistantViewModel, AssistantState> {
  AssistantViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'assistantViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$assistantViewModelHash();

  @$internal
  @override
  AssistantViewModel create() => AssistantViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AssistantState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AssistantState>(value),
    );
  }
}

String _$assistantViewModelHash() =>
    r'efcf086654bbdbfe4806d0575e2c9a0b9dedc6ab';

abstract class _$AssistantViewModel extends $Notifier<AssistantState> {
  AssistantState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AssistantState, AssistantState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AssistantState, AssistantState>,
              AssistantState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
