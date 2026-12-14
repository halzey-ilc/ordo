import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/onboarding/data/onboarding_providers.dart';
import 'package:ordo/features/onboarding/domain/onboarding_repository.dart';
import 'package:ordo/features/onboarding/presentation/loading_screen.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_person_step.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_view_model.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_gate.g.dart';

/// На чём гость остановился: из этого получается заголовок входа.
enum AccountReason { book, torg, sell, chat, orders, passport }

/// Вход открыт поверх Маркета. Пока он открыт, маршрутизатор не уводит с
/// Маркета: иначе выбранный товар под входом пропал бы.
@Riverpod(keepAlive: true)
class AccountGateOpen extends _$AccountGateOpen {
  @override
  bool build() => false;

  // Вызовы читаются как глаголы: открыли, закрыли.
  // ignore: use_setters_to_change_properties
  void set({required bool open}) => state = open;
}

/// Дело, для которого нужен аккаунт. Вошедшему — сразу `true`, гостю —
/// вход поверх экрана; после входа человек остаётся, где был.
Future<bool> requireAccount(
  BuildContext context,
  WidgetRef ref,
  AccountReason reason,
) async {
  if (ref.read(currentUserIdProvider) != null) return true;
  final gate = ref.read(accountGateOpenProvider.notifier)..set(open: true);
  try {
    final done = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AccountGateScreen(reason: reason),
      ),
    );
    return done ?? false;
  } finally {
    gate.set(open: false);
  }
}

/// Вход покупателя: способ входа, затем имя, если его ещё не знаем.
class AccountGateScreen extends ConsumerStatefulWidget {
  const new({required this.reason, super.key});

  final AccountReason reason;

  @override
  ConsumerState<AccountGateScreen> createState() => _AccountGateScreenState();
}

class _AccountGateScreenState extends ConsumerState<AccountGateScreen> {
  bool _left = false;

  void _done() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pop(true);
  }

  /// Новый человек пришёл покупать: выбор роли ему не показываем.
  Future<void> _newcomer() async {
    final me = await ref.read(myProfileProvider.future);
    if (!mounted) return;
    final ready = await ref
        .read(onboardingViewModelProvider.notifier)
        .chooseBuyer(nameKnown: (me?.name ?? '').isNotEmpty);
    if (ready) _done();
  }

  void _onStatus(SessionStatus? status) {
    switch (status) {
      case SessionStatus.buyer || SessionStatus.ready:
        _done();
      case SessionStatus.needsShop:
        unawaited(_newcomer());
      case SessionStatus.signedOut || SessionStatus.loading || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref
      // Держим профиль живым: без слушателя он закрывается раньше, чем
      // [_newcomer] дождётся имени, и вход зависает.
      ..listen(myProfileProvider, (_, _) {})
      ..listen(
        sessionStatusProvider.select((s) => s.value),
        (_, status) => _onStatus(status),
      );
    final status = ref.watch(sessionStatusProvider).value;
    final step = ref.watch(onboardingViewModelProvider.select((s) => s.step));
    if (status == null || status == SessionStatus.signedOut) {
      return SignInScreen(
        title: switch (widget.reason) {
          AccountReason.book => l10n.gateBook,
          AccountReason.torg => l10n.gateTorg,
          AccountReason.sell => l10n.gateSell,
          AccountReason.chat => l10n.gateChat,
          AccountReason.orders => l10n.gateOrders,
          AccountReason.passport => l10n.gatePassport,
        },
        subtitle: l10n.gateSubtitle,
        onClose: () => Navigator.of(context).pop(false),
      );
    }
    if (status == SessionStatus.needsShop && step == OnboardingStep.person) {
      return Scaffold(
        backgroundColor: OrdoColors.background,
        body: SafeArea(child: OnboardingPersonStep(onBuyer: _done)),
      );
    }
    return LoadingScreen(onMarket: () => Navigator.of(context).pop(false));
  }
}

/// Вкладка, которой у гостя ещё нет: что здесь появится и кнопка входа.
class GuestInvite extends ConsumerWidget {
  const new({
    required this.reason,
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final AccountReason reason;
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrdoEmptyState(
    icon: icon,
    title: title,
    message: message,
    actions: [
      OrdoButton(
        label: AppLocalizations.of(context).gateSignIn,
        onPressed: () => unawaited(requireAccount(context, ref, reason)),
      ),
    ],
  );
}
