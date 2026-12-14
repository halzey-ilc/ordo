import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';

/// Где пользователь в жизненном цикле: от входа до работы в магазине.
enum SessionStatus {
  /// Не вошёл.
  signedOut,

  /// Вошёл, но данные с сервера ещё ни разу не загружались.
  loading,

  /// Вошёл, магазина нет и выбора ещё не было — нужен онбординг.
  needsShop,

  /// Покупатель: только Маркет, Торг и свои чаты.
  buyer,

  /// Есть магазин, можно работать (в том числе офлайн).
  ready,
}

/// Создание магазина и состояние сессии.
abstract interface class OnboardingRepository {
  /// Текущее состояние и все изменения.
  Stream<SessionStatus> watchStatus();

  /// Создаёт магазин, первую точку и делает пользователя владельцем.
  /// Повтор безопасен: сервер вернёт уже созданный магазин.
  Future<Result<String, OnboardingFailure>> createShop(ShopDraft draft);
}
