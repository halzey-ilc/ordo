import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/code_cells.dart';
import 'package:ordo/features/auth/presentation/phone_input_formatter.dart';
import 'package:ordo/features/auth/presentation/sign_in_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// F-01a. Вход по номеру телефона и коду из SMS на одном экране: после
/// отправки кода под номером появляются клетки кода.
class SignInScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signInViewModelProvider);
    final isCodeStep = state.step == SignInStep.code;
    final error = _errorText(l10n, state.error);
    final codeError = isCodeStep ? error : null;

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
                    const SizedBox(height: OrdoSpacing.xxxl),
                    const _Brand(),
                    const SizedBox(height: OrdoSpacing.xxl),
                    Text(l10n.signInTitle, style: OrdoTypography.largeTitle),
                    const SizedBox(height: OrdoSpacing.sm),
                    Text(
                      l10n.signInSubtitle,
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
                      autofocus: true,
                      large: true,
                    ),
                    AnimatedSize(
                      duration: OrdoMotion.of(context, OrdoMotion.base),
                      curve: OrdoMotion.curve,
                      alignment: Alignment.topCenter,
                      child: isCodeStep
                          ? _CodeSection(
                              controller: _code,
                              errorText: codeError,
                              busy: state.isBusy,
                              sentAt: state.codeSentAt,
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
                        : l10n.signInRequestCode,
                    loading: state.isBusy,
                    onPressed: submit,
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

  static String? _errorText(AppLocalizations l10n, Failure? error) =>
      switch (error) {
        null => null,
        PhoneNumberEmpty() => l10n.signInErrorPhoneEmpty,
        PhoneNumberInvalid() => l10n.signInErrorPhoneInvalid,
        AuthCodeIncomplete() => l10n.signInErrorCodeIncomplete,
        AuthInvalidCode() => l10n.signInErrorInvalidCode,
        AuthUnknownPhone() => l10n.signInErrorUnknownPhone,
        AuthNetworkError() => l10n.signInErrorNetwork,
        AuthRateLimited() => l10n.signInErrorRateLimited,
        _ => l10n.signInErrorUnexpected,
      };
}

/// Знак и слово «ordo» над заголовком.
class _Brand extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const OrdoMark(size: 40),
      const SizedBox(width: OrdoSpacing.md),
      Text(
        AppLocalizations.of(context).signInWordmark,
        style: OrdoTypography.title1.copyWith(
          fontWeight: OrdoTypography.bold,
          letterSpacing: -1,
        ),
      ),
    ],
  );
}

/// Клетки кода и строка «Код вставится сам» / «Ещё раз через 0:42».
class _CodeSection extends StatelessWidget {
  const new({
    required this.controller,
    required this.errorText,
    required this.busy,
    required this.sentAt,
    required this.onCompleted,
    required this.onResend,
  });

  final TextEditingController controller;
  final String? errorText;
  final bool busy;
  final DateTime? sentAt;
  final ValueChanged<String> onCompleted;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    return Padding(
      padding: const EdgeInsets.only(top: OrdoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.signInCodeLabel,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          CodeCells(
            controller: controller,
            length: SignInViewModel.codeLength,
            semanticLabel: l10n.signInCodeLabel,
            hasError: errorText != null,
            enabled: !busy,
            onCompleted: onCompleted,
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  errorText ?? l10n.signInCodeAutofill,
                  style: errorText == null
                      ? muted
                      : muted.copyWith(color: OrdoColors.danger),
                ),
              ),
              _ResendTimer(sentAt: sentAt, onResend: busy ? null : onResend),
            ],
          ),
        ],
      ),
    );
  }
}

/// Обратный отсчёт до повторной отправки, затем ссылка «Отправить ещё раз».
class _ResendTimer extends StatefulWidget {
  const new({required this.sentAt, required this.onResend});

  final DateTime? sentAt;
  final VoidCallback? onResend;

  @override
  State<_ResendTimer> createState() => _ResendTimerState();
}

class _ResendTimerState extends State<_ResendTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left == Duration.zero) _ticker?.cancel();
      setState(() {});
    });
  }

  @override
  void didUpdateWidget(_ResendTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sentAt != widget.sentAt) _start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration get _left {
    final sentAt = widget.sentAt;
    if (sentAt == null) return Duration.zero;
    final left =
        SignInViewModel.resendDelay - DateTime.now().difference(sentAt);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = _left;
    if (left > Duration.zero) {
      final seconds = left.inSeconds.remainder(60).toString().padLeft(2, '0');
      return Text(
        l10n.signInResendIn('${left.inMinutes}:$seconds'),
        style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
      );
    }
    return TextButton(
      onPressed: widget.onResend,
      child: Text(l10n.signInResend),
    );
  }
}
