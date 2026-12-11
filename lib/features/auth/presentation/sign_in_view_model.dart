import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_in_view_model.g.dart';

enum SignInStep { phone, code }

@immutable
final class SignInState {
  const new({
    this.step = SignInStep.phone,
    this.phone,
    this.codeSentAt,
    this.isBusy = false,
    this.error,
  });

  final SignInStep step;

  /// Номер, на который отправлен код.
  final PhoneNumber? phone;

  /// Когда отправлен последний код: от него считается таймер повтора.
  final DateTime? codeSentAt;

  final bool isBusy;

  /// Ошибка ввода номера или входа; текст подбирает экран.
  final Failure? error;

  SignInState copyWith({bool? isBusy, Failure? error}) => SignInState(
    step: step,
    phone: phone,
    codeSentAt: codeSentAt,
    isBusy: isBusy ?? this.isBusy,
    error: error,
  );
}

/// Вход в два шага на одном экране: номер, затем код. После успешного входа
/// экран не переходит сам: маршрутизатор видит нового пользователя и уводит
/// дальше.
@riverpod
class SignInViewModel extends _$SignInViewModel {
  /// Длина кода из SMS (настройка Supabase Auth по умолчанию).
  static const codeLength = 6;

  /// Через сколько можно попросить код ещё раз. Совпадает с ограничением
  /// сервера, иначе кнопка обещала бы то, что сервер отклонит.
  static const resendDelay = Duration(seconds: 60);

  @override
  SignInState build() => const SignInState();

  Future<void> submitPhone(String input) async {
    if (state.isBusy) return;
    switch (PhoneNumber.parse(input)) {
      case Err(:final failure):
        state = SignInState(error: failure);
      case Ok(value: final phone):
        await _send(phone);
    }
  }

  /// Повторная отправка кода на тот же номер.
  Future<void> resendCode() async {
    final phone = state.phone;
    if (state.isBusy || phone == null) return;
    await _send(phone);
  }

  Future<void> _send(PhoneNumber phone) async {
    state = state.copyWith(isBusy: true);
    final result = await ref.read(authRepositoryProvider).requestCode(phone);
    if (!ref.mounted) return;
    state = switch (result) {
      Ok() => SignInState(
        step: SignInStep.code,
        phone: phone,
        codeSentAt: DateTime.now(),
      ),
      Err(:final failure) => state.copyWith(isBusy: false, error: failure),
    };
  }

  Future<void> submitCode(String code) async {
    final phone = state.phone;
    if (state.isBusy || phone == null) return;
    if (code.length != codeLength) {
      state = state.copyWith(error: const AuthCodeIncomplete());
      return;
    }
    state = state.copyWith(isBusy: true);
    final result = await ref
        .read(authRepositoryProvider)
        .verifyCode(phone, code);
    if (!ref.mounted) return;
    state = switch (result) {
      Ok() => state.copyWith(isBusy: false),
      Err(:final failure) => state.copyWith(isBusy: false, error: failure),
    };
  }

  /// Номер изменили после отправки кода: код больше не к нему.
  void changePhone() {
    if (state.step == SignInStep.phone && state.error == null) return;
    state = const SignInState();
  }
}

/// Введены не все цифры кода.
final class AuthCodeIncomplete extends Failure {
  const new();

  @override
  String get debugMessage => 'Код введён не полностью';
}
