// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_gate.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Вход открыт поверх Маркета. Пока он открыт, маршрутизатор не уводит с
/// Маркета: иначе выбранный товар под входом пропал бы.

@ProviderFor(AccountGateOpen)
final accountGateOpenProvider = AccountGateOpenProvider._();

/// Вход открыт поверх Маркета. Пока он открыт, маршрутизатор не уводит с
/// Маркета: иначе выбранный товар под входом пропал бы.
final class AccountGateOpenProvider
    extends $NotifierProvider<AccountGateOpen, bool> {
  /// Вход открыт поверх Маркета. Пока он открыт, маршрутизатор не уводит с
  /// Маркета: иначе выбранный товар под входом пропал бы.
  AccountGateOpenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountGateOpenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountGateOpenHash();

  @$internal
  @override
  AccountGateOpen create() => AccountGateOpen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$accountGateOpenHash() => r'ea055be6168177f5536cc6b3b91a5592730235d6';

/// Вход открыт поверх Маркета. Пока он открыт, маршрутизатор не уводит с
/// Маркета: иначе выбранный товар под входом пропал бы.

abstract class _$AccountGateOpen extends $Notifier<bool> {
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
