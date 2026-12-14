import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/data/supabase_auth_repository.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

class _Auth extends Mock implements GoTrueClient;

void main() {
  late _Auth auth;
  final phone = (PhoneNumber.parse(
    '555123456',
  ) as Ok<PhoneNumber, PhoneNumberFailure>).value;

  setUpAll(() => registerFallbackValue(OtpChannel.sms));
  setUp(() => auth = _Auth());

  void answer(OtpChannel channel, [AuthException? error]) =>
      when(() => auth.signInWithOtp(phone: phone.e164, channel: channel))
          .thenAnswer((_) async => error == null ? null : throw error);

  test('код уходит в WhatsApp', () async {
    answer(OtpChannel.whatsapp);
    final result = await SupabaseAuthRepository(auth).requestCode(phone);
    expect(result, isA<Ok<CodeChannel, AuthFailure>>());
    expect((result as Ok).value, CodeChannel.whatsapp);
  });

  test('WhatsApp не подключён — SMS, и мы об этом говорим', () async {
    answer(
      OtpChannel.whatsapp,
      const AuthException('x', code: 'validation_failed'),
    );
    answer(OtpChannel.sms);
    final result = await SupabaseAuthRepository(auth).requestCode(phone);
    expect((result as Ok).value, CodeChannel.sms);
  });

  test('слишком часто — ошибка, а не вторая отправка', () async {
    answer(
      OtpChannel.whatsapp,
      const AuthException('x', code: 'over_sms_send_rate_limit'),
    );
    final result = await SupabaseAuthRepository(auth).requestCode(phone);
    expect((result as Err).failure, isA<AuthRateLimited>());
    verify(
      () => auth.signInWithOtp(
        phone: phone.e164,
        channel: any(named: 'channel'),
      ),
    ).called(1);
  });

  test('неподключённый вход не открывает браузер', () async {
    final result = await SupabaseAuthRepository(auth)
        .openProvider(SignInProvider.google);
    expect((result as Err).failure, isA<AuthProviderOff>());
    verifyZeroInteractions(auth);
  });
}
