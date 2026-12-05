import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';

/// Как учитывается товар на складе.
enum ProductTracking {
  /// Каждая единица со своим IMEI или серийным номером (телефоны).
  serial('serial'),

  /// Общий остаток количеством (чехлы, зарядки).
  quantity('quantity');

  new(this.code);

  /// Значение в базе (`products.tracking`).
  final String code;

  static ProductTracking fromCode(String code) => values.firstWhere(
    (t) => t.code == code,
    orElse: () => throw ArgumentError.value(code, 'tracking'),
  );
}

/// Строка каталога: товар и сводка по его вариантам.
@immutable
final class CatalogProduct {
  const new({
    required this.id,
    required this.name,
    required this.tracking,
    required this.variantCount,
    this.brand,
    this.minPrice,
  });

  final String id;
  final String name;
  final String? brand;
  final ProductTracking tracking;
  final int variantCount;

  /// Самая низкая цена среди вариантов. `null` — вариантов нет или у них
  /// разные валюты, и сравнивать цены без курса нельзя.
  final Money? minPrice;

  @override
  bool operator ==(Object other) =>
      other is CatalogProduct &&
      other.id == id &&
      other.name == name &&
      other.brand == brand &&
      other.tracking == tracking &&
      other.variantCount == variantCount &&
      other.minPrice == minPrice;

  @override
  int get hashCode =>
      Object.hash(id, name, brand, tracking, variantCount, minPrice);
}

/// Новый товар с одним вариантом. Создаётся только через [create], поэтому
/// товар с пустым названием или отрицательной ценой не существует.
@immutable
final class NewProduct {
  const new _({
    required this.name,
    required this.tracking,
    required this.price,
  });

  /// Ограничение колонки `products.name` на сервере.
  static const maxNameLength = 300;

  static Result<NewProduct, CatalogFailure> create({
    required String name,
    required ProductTracking tracking,
    required Money price,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ProductNameEmpty());
    if (trimmed.length > maxNameLength) {
      return Err(ProductNameTooLong(trimmed.length));
    }
    if (price.amountMinor < 0) return const Err(ProductPriceInvalid());
    return Ok(NewProduct._(name: trimmed, tracking: tracking, price: price));
  }

  final String name;
  final ProductTracking tracking;

  /// Цена продажи единственного варианта.
  final Money price;
}

/// Ошибки каталога.
sealed class CatalogFailure extends Failure {
  const new();
}

final class ProductNameEmpty extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Пустое название';
}

final class ProductNameTooLong extends CatalogFailure {
  const new(this.length);

  final int length;

  @override
  String get debugMessage => 'Название длиной $length';
}

final class ProductPriceInvalid extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Цена не целое неотрицательное число';
}

/// На устройстве нет организации пользователя: синхронизация ещё не прошла
/// или пользователя исключили.
final class CatalogNoOrganization extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Нет активного членства в организации';
}
