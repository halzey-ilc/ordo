import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/sign_in_view_model.dart';

class _MockAuth extends Mock implements AuthRepository;

void main() {
  late _MockAuth auth;
  late ProviderContainer container;
  final phone = (PhoneNumber.parse(
    '555123456',
  ) as Ok<PhoneNumber, PhoneNumberFailure>).value;

  setUpAll(() => registerFallbackValue(phone));

  setUp(() {
    auth = _MockAuth();
    when(() => auth.demoCode(any())).thenAnswer((_) async => null);
    // Подписка держит ViewModel живым между вызовами.
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
    )..listen(signInViewModelProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  SignInViewModel vm() => container.read(signInViewModelProvider.notifier);
  SignInState state() => container.read(signInViewModelProvider);

  test('неверный номер не уходит на сервер', () async {
    await vm().submitPhone('12');
    expect(state().error, isA<PhoneNumberInvalid>());
    verifyNever(() => auth.requestCode(any()));
  });

  test('демо-код доходит до экрана вместе с шагом кода', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
    when(() => auth.demoCode(phone)).thenAnswer((_) async => '482913');
    await vm().submitPhone('555 12 34 56');
    expect(state().step, SignInStep.code);
    expect(state().demoCode, '482913');
  });

  test('после отправки кода — шаг кода и время отправки', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
    await vm().submitPhone('555 12 34 56');
    expect(state().step, SignInStep.code);
    expect(state().phone, phone);
    expect(state().codeSentAt, isNotNull);
    expect(state().isBusy, isFalse);
  });

  test('ошибка сервера при отправке остаётся на шаге номера', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Err(AuthRateLimited()));
    await vm().submitPhone('555123456');
    expect(state().step, SignInStep.phone);
    expect(state().error, isA<AuthRateLimited>());
  });

  test('неполный код не уходит на сервер', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
    await vm().submitPhone('555123456');
    await vm().submitCode('123');
    expect(state().error, isA<AuthCodeIncomplete>());
    verifyNever(() => auth.verifyCode(any(), any()));
  });

  test('неверный код показывает ошибку и не сбрасывает номер', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
    when(() => auth.verifyCode(phone, '000000'))
        .thenAnswer((_) async => const Err(AuthInvalidCode()));
    await vm().submitPhone('555123456');
    await vm().submitCode('000000');
    expect(state().error, isA<AuthInvalidCode>());
    expect(state().step, SignInStep.code);
    expect(state().phone, phone);
  });

  test('повторная отправка идёт на тот же номер и сбрасывает таймер', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
    await vm().submitPhone('555123456');
    final first = state().codeSentAt!;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await vm().resendCode();
    verify(() => auth.requestCode(phone)).called(2);
    expect(state().codeSentAt!.isAfter(first), isTrue);
  });

  test('смена номера возвращает к шагу номера', () async {
    when(() => auth.requestCode(phone))
        .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
    await vm().submitPhone('555123456');
    vm().changePhone();
    expect(state().step, SignInStep.phone);
    expect(state().phone, isNull);
  });
}
