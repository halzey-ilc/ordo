import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// Ниша магазина. В Релизе 1 работает только техника.
enum Niche {
  electronics('electronics', isAvailable: true),
  clothing('clothing'),
  market('market'),
  grocery('grocery');

  new(this.code, {this.isAvailable = false});

  /// Значение в базе (`organizations.niche`).
  final String code;

  /// `false` — показываем как «скоро», выбрать нельзя.
  final bool isAvailable;
}

/// Данные нового магазина. Создаётся только через [create].
@immutable
final class ShopDraft {
  const new _({
    required this.shopName,
    required this.niche,
    required this.locationName,
    this.locationAddress,
    this.ownerName,
  });

  /// Ограничение колонок `organizations.name` и `locations.name`.
  static const maxNameLength = 200;

  static Result<ShopDraft, OnboardingFailure> create({
    required String shopName,
    required Niche niche,
    required String locationName,
    String? locationAddress,
    String? ownerName,
  }) {
    final shop = shopName.trim();
    final location = locationName.trim();
    if (shop.isEmpty) return const Err(ShopNameEmpty());
    if (location.isEmpty) return const Err(LocationNameEmpty());
    if (shop.length > maxNameLength || location.length > maxNameLength) {
      return const Err(NameTooLong());
    }
    if (!niche.isAvailable) return const Err(NicheNotAvailable());
    String? orNull(String? v) =>
        (v == null || v.trim().isEmpty) ? null : v.trim();
    return Ok(
      ShopDraft._(
        shopName: shop,
        niche: niche,
        locationName: location,
        locationAddress: orNull(locationAddress),
        ownerName: orNull(ownerName),
      ),
    );
  }

  final String shopName;
  final Niche niche;
  final String locationName;
  final String? locationAddress;
  final String? ownerName;
}

/// Ошибки онбординга.
sealed class OnboardingFailure extends Failure {
  const new();
}

final class ShopNameEmpty extends OnboardingFailure {
  const new();

  @override
  String get debugMessage => 'Пустое название магазина';
}

final class LocationNameEmpty extends OnboardingFailure {
  const new();

  @override
  String get debugMessage => 'Пустое название точки';
}

final class NameTooLong extends OnboardingFailure {
  const new();

  @override
  String get debugMessage => 'Название длиннее 200 символов';
}

final class NicheNotAvailable extends OnboardingFailure {
  const new();

  @override
  String get debugMessage => 'Ниша ещё не доступна';
}

/// Регистрация требует сети.
final class OnboardingNetworkError extends OnboardingFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи с сервером';
}

final class OnboardingUnexpected extends OnboardingFailure {
  const new(this.details);

  final String details;

  @override
  String get debugMessage => details;
}
