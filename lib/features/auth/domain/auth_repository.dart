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

/// Куда пришёл код.
enum CodeChannel { whatsapp, sms }

/// Вход без номера: через чужой аккаунт, в браузере.
enum SignInProvider { telegram, google }

/// Вход по номеру телефона и коду либо через Telegram и Google.
abstract interface class AuthRepository {
  /// Текущий пользователь; `null` — не вошёл. Работает без сети: сессия
  /// хранится на устройстве.
  AuthUser? get currentUser;

  /// Текущий пользователь и все его изменения (вход, выход).
  Stream<AuthUser?> watchUser();

  /// Отправить код на номер. Сначала в WhatsApp: он есть у всех и дешевле.
  /// Не настроен на сервере — придёт SMS.
  Future<Result<CodeChannel, AuthFailure>> requestCode(PhoneNumber phone);

  /// Код, отправленный на [phone], — только в демо-сборке, где SMS ещё не
  /// подключены. В остальных всегда `null`.
  Future<String?> demoCode(PhoneNumber phone);

  /// Проверить код и войти.
  Future<Result<AuthUser, AuthFailure>> verifyCode(
    PhoneNumber phone,
    String code,
  );

  /// Открыть вход через [provider] в браузере. Успех — браузер открылся;
  /// о самом входе сообщит [watchUser], когда человек вернётся.
  Future<Result<void, AuthFailure>> openProvider(SignInProvider provider);

  /// Вошёл через Telegram или Google: добавить номер к своему аккаунту.
  Future<Result<CodeChannel, AuthFailure>> requestPhoneLink(PhoneNumber phone);

  Future<Result<void, AuthFailure>> confirmPhoneLink(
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

/// Этот номер уже у другого аккаунта: входить нужно по нему.
final class AuthPhoneTaken extends AuthFailure {
  const new();

  @override
  String get debugMessage => 'Номер занят другим аккаунтом';
}

/// Способ входа есть в приложении, но на сервере ещё не подключён.
final class AuthProviderOff extends AuthFailure {
  const new(this.provider);

  final SignInProvider provider;

  @override
  String get debugMessage => 'Вход не подключён: ${provider.name}';
}

/// Неожиданный ответ сервера.
final class AuthUnexpected extends AuthFailure {
  const new(this.details);

  final String details;

  @override
  String get debugMessage => details;
}
