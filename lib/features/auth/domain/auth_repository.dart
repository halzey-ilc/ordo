import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';

/// Вошедший пользователь.
@immutable
final class AuthUser {
  const new({required this.id, this.phone});

  /// UUID пользователя Supabase Auth, он же `profiles.id`.
  final String id;
  final String? phone;

  @override
  bool operator ==(Object other) =>
      other is AuthUser && other.id == id && other.phone == phone;

  @override
  int get hashCode => Object.hash(id, phone);
}

/// Вход по номеру телефона и коду из SMS.
abstract interface class AuthRepository {
  /// Текущий пользователь; `null` — не вошёл. Работает без сети: сессия
  /// хранится на устройстве.
  AuthUser? get currentUser;

  /// Текущий пользователь и все его изменения (вход, выход).
  Stream<AuthUser?> watchUser();

  /// Отправить код на номер.
  Future<Result<void, AuthFailure>> requestCode(PhoneNumber phone);

  /// Проверить код и войти.
  Future<Result<AuthUser, AuthFailure>> verifyCode(
    PhoneNumber phone,
    String code,
  );
}

/// Ошибки входа.
sealed class AuthFailure extends Failure {
  const new();
}

/// Неверный или просроченный код.
final class AuthInvalidCode extends AuthFailure {
  const new();

  @override
  String get debugMessage => 'Неверный или просроченный код';
}

/// Номера нет среди пользователей. Регистрация нового магазина появится
/// вместе с онбордингом, сейчас входят только существующие пользователи.
final class AuthUnknownPhone extends AuthFailure {
  const new();

  @override
  String get debugMessage => 'Пользователь с таким номером не найден';
}

/// Нет связи с сервером. Вход требует сети, работа после входа — нет.
final class AuthNetworkError extends AuthFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи с сервером авторизации';
}

/// Слишком частые запросы кода.
final class AuthRateLimited extends AuthFailure {
  const new();

  @override
  String get debugMessage => 'Слишком много запросов';
}

/// Неожиданный ответ сервера.
final class AuthUnexpected extends AuthFailure {
  const new(this.details);

  final String details;

  @override
  String get debugMessage => details;
}
