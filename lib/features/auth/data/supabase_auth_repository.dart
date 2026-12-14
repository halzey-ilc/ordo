import 'package:logging/logging.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

final _log = Logger('auth');

/// Вход через Supabase Auth: код в WhatsApp или SMS, Telegram, Google.
final class SupabaseAuthRepository implements AuthRepository {
  const new(this._auth, {this.ready = const {}, this.readDemoCode});

  final GoTrueClient _auth;

  /// Что уже подключено на сервере. Неподключённый вход браузер показал бы
  /// страницей с ошибкой на английском.
  final Set<SignInProvider> ready;

  /// Откуда демо-сборка берёт код. `null` — обычная сборка.
  final Future<String?> Function(String phone)? readDemoCode;

  /// Куда браузер возвращает после входа. Та же ссылка — в
  /// `AndroidManifest.xml`, `Info.plist` и списке разрешённых на сервере.
  static const callback = 'kg.ordo.ordo://login-callback';

  @override
  AuthUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Stream<AuthUser?> watchUser() async* {
    yield currentUser;
    yield* _auth.onAuthStateChange
        .map((s) => _toUser(s.session?.user))
        // Отказался от входа в браузере: это не сбой, человек просто
        // остаётся там, где был.
        .handleError(
          (Object e) => _log.info('Вход в браузере не завершён', e),
          test: (e) => e is AuthException,
        );
  }

  @override
  Future<Result<CodeChannel, AuthFailure>> requestCode(
    PhoneNumber phone,
  ) async {
    Future<void> send(OtpChannel channel) =>
        _auth.signInWithOtp(phone: phone.e164, channel: channel);
    try {
      await send(OtpChannel.whatsapp);
      return const Ok(CodeChannel.whatsapp);
    } on AuthException catch (e) {
      if (!_noWhatsapp(e)) return Err(_mapError(e));
      _log.warning('Код в WhatsApp не ушёл, отправляем SMS', e);
    }
    try {
      await send(OtpChannel.sms);
      return const Ok(CodeChannel.sms);
    } on AuthException catch (e) {
      return Err(_mapError(e));
    }
  }

  @override
  Future<String?> demoCode(PhoneNumber phone) async {
    try {
      return await readDemoCode?.call(phone.e164);
    } on Exception catch (e) {
      // Код уже отправлен: вход не ломаем, просто нечего подсказать.
      _log.warning('Демо-код не прочитан', e);
      return null;
    }
  }

  @override
  Future<Result<AuthUser, AuthFailure>> verifyCode(
    PhoneNumber phone,
    String code,
  ) async {
    try {
      final response = await _auth.verifyOTP(
        phone: phone.e164,
        token: code.trim(),
        type: OtpType.sms,
      );
      final user = _toUser(response.user);
      if (user == null) return const Err(AuthUnexpected('Нет пользователя'));
      return Ok(user);
    } on AuthException catch (e) {
      return Err(_mapError(e));
    }
  }

  @override
  Future<Result<void, AuthFailure>> openProvider(
    SignInProvider provider,
  ) async {
    if (!ready.contains(provider)) return Err(AuthProviderOff(provider));
    try {
      final opened = await _auth.signInWithOAuth(
        switch (provider) {
          SignInProvider.google => OAuthProvider.google,
          // Telegram подключён как свой OIDC-провайдер (ADR 0017).
          SignInProvider.telegram => const OAuthProvider('custom:telegram'),
        },
        redirectTo: callback,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      return opened
          ? const Ok(null)
          : const Err(AuthUnexpected('Браузер не открылся'));
    } on AuthException catch (e) {
      return Err(_mapError(e));
    }
  }

  @override
  Future<Result<CodeChannel, AuthFailure>> requestPhoneLink(
    PhoneNumber phone,
  ) async {
    try {
      await _auth.updateUser(UserAttributes(phone: phone.e164));
      // Канал для смены номера сервер не спрашивает: всегда SMS.
      return const Ok(CodeChannel.sms);
    } on AuthException catch (e) {
      return Err(_mapError(e));
    }
  }

  @override
  Future<Result<void, AuthFailure>> confirmPhoneLink(
    PhoneNumber phone,
    String code,
  ) async {
    try {
      await _auth.verifyOTP(
        phone: phone.e164,
        token: code.trim(),
        type: OtpType.phoneChange,
      );
      return const Ok(null);
    } on AuthException catch (e) {
      return Err(_mapError(e));
    }
  }

  static AuthUser? _toUser(User? user) => user == null
      ? null
      : AuthUser(
          id: user.id,
          phone: (user.phone ?? '').isEmpty ? null : user.phone,
        );

  /// WhatsApp на сервере не подключён либо оператор его не доставил.
  static bool _noWhatsapp(AuthException e) =>
      e is! AuthRetryableFetchException &&
      (e.code == 'validation_failed' || e.code == 'sms_send_failed');

  static AuthFailure _mapError(AuthException e) {
    if (e is AuthRetryableFetchException) return const AuthNetworkError();
    switch (e.code) {
      case 'otp_expired' || 'invalid_credentials':
        return const AuthInvalidCode();
      case 'otp_disabled' || 'user_not_found' || 'signup_disabled':
        return const AuthUnknownPhone();
      case 'over_sms_send_rate_limit' || 'over_request_rate_limit':
        return const AuthRateLimited();
      case 'phone_exists' || 'user_already_exists':
        return const AuthPhoneTaken();
    }
    _log.warning('Неожиданная ошибка входа', e);
    return AuthUnexpected(e.toString());
  }
}
