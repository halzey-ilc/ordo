import 'package:logging/logging.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

final _log = Logger('auth');

/// Вход через Supabase Auth: SMS-код на номер телефона.
final class SupabaseAuthRepository implements AuthRepository {
  const new(this._auth);

  final GoTrueClient _auth;

  @override
  AuthUser? get currentUser => _toUser(_auth.currentUser);

  @override
  Stream<AuthUser?> watchUser() async* {
    yield currentUser;
    yield* _auth.onAuthStateChange.map((s) => _toUser(s.session?.user));
  }

  @override
  Future<Result<void, AuthFailure>> requestCode(PhoneNumber phone) async {
    try {
      await _auth.signInWithOtp(phone: phone.e164, shouldCreateUser: false);
      return const Ok(null);
    } on AuthException catch (e) {
      return Err(_mapError(e));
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

  static AuthUser? _toUser(User? user) =>
      user == null ? null : AuthUser(id: user.id, phone: user.phone);

  static AuthFailure _mapError(AuthException e) {
    if (e is AuthRetryableFetchException) return const AuthNetworkError();
    switch (e.code) {
      case 'otp_expired' || 'invalid_credentials':
        return const AuthInvalidCode();
      case 'otp_disabled' || 'user_not_found' || 'signup_disabled':
        return const AuthUnknownPhone();
      case 'over_sms_send_rate_limit' || 'over_request_rate_limit':
        return const AuthRateLimited();
    }
    _log.warning('Неожиданная ошибка входа', e);
    return AuthUnexpected(e.toString());
  }
}
