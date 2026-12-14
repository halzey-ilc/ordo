import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/sign_in_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ошибка входа словами человека.
String? authErrorText(AppLocalizations l10n, Failure? error) => switch (error) {
  null => null,
  PhoneNumberEmpty() => l10n.signInErrorPhoneEmpty,
  PhoneNumberInvalid() => l10n.signInErrorPhoneInvalid,
  AuthCodeIncomplete() => l10n.signInErrorCodeIncomplete,
  AuthInvalidCode() => l10n.signInErrorInvalidCode,
  AuthUnknownPhone() => l10n.signInErrorUnknownPhone,
  AuthNetworkError() => l10n.signInErrorNetwork,
  AuthRateLimited() => l10n.signInErrorRateLimited,
  AuthPhoneTaken() => l10n.signInErrorPhoneTaken,
  AuthProviderOff(:final provider) => l10n.signInErrorProviderOff(
    providerName(provider),
  ),
  _ => l10n.signInErrorUnexpected,
};

/// Имена собственные не переводятся.
String providerName(SignInProvider provider) => switch (provider) {
  SignInProvider.telegram => 'Telegram',
  SignInProvider.google => 'Google',
};
