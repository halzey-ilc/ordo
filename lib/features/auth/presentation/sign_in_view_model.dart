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
    this.isBusy = false,
    this.error,
  });

  final SignInStep step;

  /// Номер, на который отправлен код.
  final PhoneNumber? phone;
  final bool isBusy;

  /// Ошибка ввода номера или входа; текст подбирает экран.
  final Failure? error;

  SignInState copyWith({
    SignInStep? step,
    PhoneNumber? phone,
    bool? isBusy,
    Failure? error,
  }) => SignInState(
    step: step ?? this.step,
    phone: phone ?? this.phone,
    isBusy: isBusy ?? this.isBusy,
    error: error,
  );
}

/// Вход в два шага: номер, затем код. После успешного входа экран не
/// переходит сам: маршрутизатор видит нового пользователя и уводит дальше.
@riverpod
class SignInViewModel extends _$SignInViewModel {
  @override
  SignInState build() => const SignInState();

  Future<void> submitPhone(String input) async {
    if (state.isBusy) return;
    switch (PhoneNumber.parse(input)) {
      case Err(:final failure):
        state = state.copyWith(error: failure);
      case Ok(value: final phone):
        state = state.copyWith(isBusy: true);
        final result = await ref
            .read(authRepositoryProvider)
            .requestCode(phone);
        if (!ref.mounted) return;
        state = switch (result) {
          Ok() => SignInState(step: SignInStep.code, phone: phone),
          Err(:final failure) => state.copyWith(isBusy: false, error: failure),
        };
    }
  }

  Future<void> submitCode(String code) async {
    final phone = state.phone;
    if (state.isBusy || phone == null) return;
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

  void changePhone() => state = const SignInState();
}
