import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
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
    this.channel = CodeChannel.whatsapp,
    this.isBusy = false,
    this.demoCode,
    this.error,
  });

  final SignInStep step;

  /// Номер, на который отправлен код.
  final PhoneNumber? phone;

  /// Когда отправлен последний код: от него считается таймер повтора.
  final DateTime? codeSentAt;

  /// Куда ушёл код: подпись под клетками не должна врать.
  final CodeChannel channel;

  /// Код для показа в демо-сборке; в обычной `null`.
  final String? demoCode;

  final bool isBusy;

  /// Ошибка ввода номера или входа; текст подбирает экран.
  final Failure? error;

  SignInState copyWith({bool? isBusy, Failure? error}) => SignInState(
    step: step,
    phone: phone,
    codeSentAt: codeSentAt,
    channel: channel,
    demoCode: demoCode,
    isBusy: isBusy ?? this.isBusy,
    error: error,
  );
}

/// Вход в два шага на одном экране: номер, затем код. Либо одним касанием
/// через Telegram и Google. После успешного входа
/// экран не переходит сам: маршрутизатор видит нового пользователя и уводит
/// дальше.
@riverpod
class SignInViewModel extends _$SignInViewModel {
  /// Длина кода (настройка Supabase Auth по умолчанию).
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
    final auth = ref.read(authRepositoryProvider);
    final result = await auth.requestCode(phone);
    final demoCode = result is Ok ? await auth.demoCode(phone) : null;
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => SignInState(
        step: SignInStep.code,
        phone: phone,
        channel: value,
        demoCode: demoCode,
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

  /// Telegram или Google. «Занято» не держим: из браузера можно вернуться,
  /// так и не войдя, и кнопки должны остаться живыми.
  Future<void> open(SignInProvider provider) async {
    if (state.isBusy) return;
    state = const SignInState();
    final result = await ref
        .read(authRepositoryProvider)
        .openProvider(provider);
    if (!ref.mounted) return;
    if (result case Err(:final failure)) {
      state = SignInState(error: failure);
    }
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
