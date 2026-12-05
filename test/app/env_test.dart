import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/app/env.dart';

void main() {
  group('AppEnvironment.parse', () {
    test('распознаёт dev и prod', () {
      expect(AppEnvironment.parse('dev'), AppEnvironment.dev);
      expect(AppEnvironment.parse('prod'), AppEnvironment.prod);
    });

    test('падает на неизвестном значении, а не молча берёт dev', () {
      expect(() => AppEnvironment.parse('production'), throwsArgumentError);
      expect(() => AppEnvironment.parse(''), throwsArgumentError);
    });
  });

  test('без --dart-define сборка считается dev и без сервера', () {
    expect(AppEnv.fromDefines().environment, AppEnvironment.dev);
    expect(AppEnv.fromDefines().isDev, isTrue);
    expect(AppEnv.fromDefines().backend, isNull);
  });

  group('BackendConfig.fromValues', () {
    BackendConfig? config(String url, String key, String sync) =>
        BackendConfig.fromValues(
          supabaseUrl: url,
          supabasePublishableKey: key,
          powerSyncUrl: sync,
        );

    test('все три адреса заданы', () {
      final value = config('http://s', 'key', 'http://p')!;
      expect(value.supabaseUrl, 'http://s');
      expect(value.powerSyncUrl, 'http://p');
    });

    test('ничего не задано — сборка без сервера', () {
      expect(config('', '', ''), isNull);
    });

    test('половина настроек роняет запуск сразу', () {
      expect(() => config('http://s', '', 'http://p'), throwsArgumentError);
    });
  });
}
