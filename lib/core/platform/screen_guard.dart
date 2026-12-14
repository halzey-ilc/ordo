import 'package:flutter/services.dart';

/// Закрывает экран от снимков и от списка последних программ (Android).
abstract final class ScreenGuard {
  static const _channel = MethodChannel('kg.ordo/screen');

  static Future<void> set({required bool on}) async {
    try {
      await _channel.invokeMethod<void>('secure', on);
    } on MissingPluginException {
      // iOS и тесты: защиты нет, остальное работает как обычно.
    }
  }
}
