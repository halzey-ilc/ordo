import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shop_start.g.dart';

/// Что открыть сразу после регистрации магазина (F-01c).
enum ShopStart {
  /// «Открыть кассу».
  cashier,

  /// «Сначала принять товар».
  receipt,
}

/// Выбор владельца на последнем шаге регистрации. Экран регистрации
/// закрывается раньше, чем приходит магазин, поэтому выбор живёт отдельно
/// и забирается один раз, когда открылись вкладки.
@Riverpod(keepAlive: true)
class ShopStartRequest extends _$ShopStartRequest {
  @override
  ShopStart? build() => null;

  /// Запомнить выбор до появления вкладок.
  void request(ShopStart start) {
    if (state == start) return;
    state = start;
  }

  /// Отдаёт выбор и забывает его, чтобы не открыть кассу второй раз.
  ShopStart? take() {
    final start = state;
    state = null;
    return start;
  }
}
