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

  test('без --dart-define сборка считается dev', () {
    expect(AppEnv.fromDefines().environment, AppEnvironment.dev);
    expect(AppEnv.fromDefines().isDev, isTrue);
  });
}
