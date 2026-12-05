import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/sign_in_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Вход по номеру телефона и коду из SMS.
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signInViewModelProvider);
    final viewModel = ref.read(signInViewModelProvider.notifier);
    final error = _errorText(l10n, state.error);
    final isCodeStep = state.step == SignInStep.code;

    void submit() => isCodeStep
        ? viewModel.submitCode(_code.text)
        : viewModel.submitPhone(_phone.text);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            const SizedBox(height: OrdoSpacing.xxxl),
            const Center(child: OrdoMark(size: 56)),
            const SizedBox(height: OrdoSpacing.xl),
            Text(l10n.signInTitle, style: OrdoTypography.headline),
            const SizedBox(height: OrdoSpacing.lg),
            if (!isCodeStep)
              OrdoTextField(
                key: const ValueKey('phone'),
                label: l10n.signInPhoneLabel,
                hint: l10n.signInPhoneHint,
                controller: _phone,
                errorText: error,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d+\s\-()]')),
                ],
                onSubmitted: (_) => submit(),
                autofocus: true,
              )
            else ...[
              Text(
                l10n.signInCodeSent(state.phone?.formatted ?? ''),
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
              const SizedBox(height: OrdoSpacing.md),
              OrdoTextField(
                key: const ValueKey('code'),
                label: l10n.signInCodeLabel,
                controller: _code,
                errorText: error,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => submit(),
                autofocus: true,
              ),
            ],
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(
              label: isCodeStep ? l10n.signInSubmit : l10n.signInRequestCode,
              onPressed: state.isBusy ? null : submit,
            ),
            if (isCodeStep) ...[
              const SizedBox(height: OrdoSpacing.sm),
              OrdoButton.secondary(
                label: l10n.signInChangePhone,
                onPressed: state.isBusy
                    ? null
                    : () {
                        _code.clear();
                        viewModel.changePhone();
                      },
              ),
            ],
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
        AuthInvalidCode() => l10n.signInErrorInvalidCode,
        AuthUnknownPhone() => l10n.signInErrorUnknownPhone,
        AuthNetworkError() => l10n.signInErrorNetwork,
        AuthRateLimited() => l10n.signInErrorRateLimited,
        _ => l10n.signInErrorUnexpected,
      };
}
