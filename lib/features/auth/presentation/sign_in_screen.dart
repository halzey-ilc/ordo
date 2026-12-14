import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/auth_error_text.dart';
import 'package:ordo/features/auth/presentation/code_section.dart';
import 'package:ordo/features/auth/presentation/phone_input_formatter.dart';
import 'package:ordo/features/auth/presentation/provider_buttons.dart';
import 'package:ordo/features/auth/presentation/sign_in_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// F-01a. Вход на одном экране: номер и код из WhatsApp либо одно касание
/// через Telegram и Google. После отправки кода под номером появляются
/// клетки кода.
class SignInScreen extends ConsumerStatefulWidget {
  const new({this.title, this.subtitle, this.onClose, super.key});

  /// Зачем просим войти: «Чтобы забронировать телефон». `null` — просто вход.
  final String? title;
  final String? subtitle;

  /// Передумал входить. `null` — закрывать некуда.
  final VoidCallback? onClose;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final GlobalKey _codeSection = GlobalKey();

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  SignInViewModel get _viewModel => ref.read(signInViewModelProvider.notifier);

  void _onPhoneChanged(String value) {
    final sent = ref.read(signInViewModelProvider).phone;
    final same = switch (PhoneNumber.parse(value)) {
      Ok(value: final phone) => phone == sent,
      Err() => false,
    };
    if (sent != null && !same) {
      _code.clear();
      _viewModel.changePhone();
    }
  }

  /// На небольшом телефоне клетки кода появлялись под кнопкой и клавиатурой:
  /// казалось, что ничего не произошло.
  ///
  /// После кадра: клетки должны успеть встать на место.
  void _showCode() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final section = _codeSection.currentContext;
    if (!mounted || section == null) return;
    Scrollable.ensureVisible(
      section,
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      curve: OrdoMotion.curve,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(signInViewModelProvider.select((s) => s.step), (_, step) {
      if (step == SignInStep.code) _showCode();
    });
    final state = ref.watch(signInViewModelProvider);
    final demo = ref.watch(demoSignInProvider);
    final isCodeStep = state.step == SignInStep.code;
    final error = authErrorText(l10n, state.error);
    // Клавиатура открыта — место нужнее клеткам кода, чем другим входам.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    void submit() => isCodeStep
        ? _viewModel.submitCode(_code.text)
        : _viewModel.submitPhone(_phone.text);

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AutofillGroup(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.screen,
                  ),
                  children: [
                    _Top(onClose: widget.onClose),
                    SizedBox(height: typing ? OrdoSpacing.lg : OrdoSpacing.xxl),
                    Text(
                      widget.title ?? l10n.signInTitle,
                      style: OrdoTypography.largeTitle,
                    ),
                    const SizedBox(height: OrdoSpacing.sm),
                    Text(
                      widget.subtitle ??
                          (demo
                              ? l10n.signInDemoSubtitle
                              : l10n.signInSubtitle),
                      style: OrdoTypography.body.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                    const SizedBox(height: OrdoSpacing.xl),
                    OrdoTextField(
                      label: l10n.signInPhoneLabel,
                      hint: l10n.signInPhoneHint,
                      prefixText: '+${PhoneNumber.countryCode}',
                      controller: _phone,
                      errorText: isCodeStep ? null : error,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [
                        AutofillHints.telephoneNumberNational,
                      ],
                      inputFormatters: [NationalPhoneFormatter()],
                      onChanged: _onPhoneChanged,
                      onSubmitted: (_) => submit(),
                      large: true,
                    ),
                    OrdoAnimatedSize(
                      alignment: Alignment.topCenter,
                      onEnd: _showCode,
                      child: isCodeStep
                          ? CodeSection(
                              key: _codeSection,
                              controller: _code,
                              errorText: error,
                              busy: state.isBusy,
                              sentAt: state.codeSentAt,
                              channel: state.channel,
                              demoCode: state.demoCode,
                              onCompleted: _viewModel.submitCode,
                              onResend: () {
                                _code.clear();
                                unawaited(_viewModel.resendCode());
                              },
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.screen,
                OrdoSpacing.sm,
                OrdoSpacing.screen,
                OrdoSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OrdoButton(
                    label: isCodeStep
                        ? l10n.signInSubmit
                        : demo
                        ? l10n.phoneLinkSend
                        : l10n.signInRequestCode,
                    icon: isCodeStep || demo ? null : OrdoIcons.whatsapp,
                    loading: state.isBusy,
                    onPressed: submit,
                  ),
                  if (!isCodeStep && !typing)
                    ProviderButtons(
                      onOpen: state.isBusy
                          ? null
                          : (p) => unawaited(_viewModel.open(p)),
                    ),
                  const SizedBox(height: OrdoSpacing.md),
                  Text(
                    l10n.signInTerms,
                    textAlign: TextAlign.center,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Слово «ordo» и крестик.
class _Top extends StatelessWidget {
  const new({required this.onClose});

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: OrdoSpacing.md),
    child: SizedBox(
      height: OrdoSizes.minTouchTarget,
      child: Row(
        children: [
          const OrdoWordmark(height: 34),
          const Spacer(),
          if (onClose case final close?)
            OrdoCircleButton(
              icon: OrdoIcons.close,
              semanticLabel: AppLocalizations.of(context).signInClose,
              onPressed: close,
            ),
        ],
      ),
    ),
  );
}
