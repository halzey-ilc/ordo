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
    this.photoPath,
    this.onHand = 0,
    this.oldestReceivedAt,
    this.tradeInCount = 0,
    this.categoryId,
    this.searchText = '',
  });

  /// Слова запроса строчными. Считаются один раз на весь список.
  static List<String> searchWords(String query) => [
    for (final word in query.toLowerCase().split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ];

  /// Есть ли в товаре все слова. Пустой запрос подходит всем.
  bool matches(List<String> words) => words.every(searchText.contains);

  final String? categoryId;

  /// Название, бренд, варианты, артикулы и штрихкоды строчными: готовится
  /// один раз, чтобы поиск на каждую букву не читал базу заново.
  final String searchText;

  /// Сколько штук на всех точках.
  final int onHand;

  /// Когда принят самый давний телефон, который ещё на складе.
  final DateTime? oldestReceivedAt;

  /// Сколько телефонов на складе пришли через trade-in.
  final int tradeInCount;

  /// Остаток кончается: пора заказывать.
  static const lowStock = 3;

  /// После стольких дней на складе товар считается залежавшимся.
  static const staleDays = 30;

  bool get isOut => onHand <= 0;
  bool get isLow => onHand > 0 && onHand <= lowStock;

  /// Сколько дней лежит самый давний экземпляр. `null` — не телефон.
  int? daysOnShelf(DateTime now) => oldestReceivedAt == null
      ? null
      : now.difference(oldestReceivedAt!).inDays;

  bool isStale(DateTime now) => (daysOnShelf(now) ?? 0) >= staleDays;

  final String id;
  final String name;
  final String? brand;
  final ProductTracking tracking;
  final int variantCount;

  /// Самая низкая цена среди вариантов. `null` — вариантов нет или у них
  /// разные валюты, и сравнивать цены без курса нельзя.
  final Money? minPrice;

  /// Путь фото в хранилище. `null` — фото нет.
  final String? photoPath;

  @override
  bool operator ==(Object other) =>
      other is CatalogProduct &&
      other.id == id &&
      other.name == name &&
      other.brand == brand &&
      other.tracking == tracking &&
      other.variantCount == variantCount &&
      other.minPrice == minPrice &&
      other.photoPath == photoPath &&
      other.categoryId == categoryId &&
      other.searchText == searchText &&
      other.onHand == onHand &&
      other.oldestReceivedAt == oldestReceivedAt &&
      other.tradeInCount == tradeInCount;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    brand,
    tracking,
    variantCount,
    minPrice,
    photoPath,
    onHand,
    oldestReceivedAt,
    tradeInCount,
  );
}

/// Категория каталога.
@immutable
final class Category {
  const new({required this.id, required this.name});

  /// Ограничение колонки `categories.name` на сервере.
  static const maxNameLength = 200;

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is Category && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Тип кастомного поля (`custom_fields.field_type`).
enum CustomFieldType {
  text('text'),
  number('number'),
  percent('percent'),
  boolean('bool'),
  select('select'),
  date('date');

  new(this.code);

  final String code;

  static CustomFieldType? fromCode(String? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

/// Кастомное поле ниши: «Цвет», «Память», «Состояние».
@immutable
final class CustomField {
  const new({
    required this.key,
    required this.label,
    required this.type,
    this.options = const [],
    this.isRequired = false,
  });

  final String key;
  final String label;
  final CustomFieldType type;

  /// Варианты выбора для [CustomFieldType.select].
  final List<String> options;
  final bool isRequired;
}

/// Вариант товара в карточке.
@immutable
final class ProductVariant {
  const new({
    required this.id,
    required this.name,
    required this.salePrice,
    required this.minPrice,
    this.sku,
    this.barcode,
    this.warrantyMonths,
    this.attributes = const {},
  });

  final String id;
  final String name;
  final Money salePrice;

  /// Ниже этой цены продавец без владельца не продаст.
  final Money minPrice;
  final String? sku;
  final String? barcode;
  final int? warrantyMonths;

  /// Значения кастомных полей варианта по ключу.
  final Map<String, Object?> attributes;
}

/// Товар целиком: для карточки и редактора.
@immutable
final class ProductDetails {
  const new({
    required this.id,
    required this.orgId,
    required this.name,
    required this.tracking,
    required this.variants,
    this.brand,
    this.category,
    this.photoPath,
  });

  final String id;
  final String orgId;
  final String? photoPath;
  final String name;
  final String? brand;
  final Category? category;
  final ProductTracking tracking;
  final List<ProductVariant> variants;
}

/// Вариант в редакторе. Создаётся только через [create].
@immutable
final class VariantDraft {
  const new _({
    required this.name,
    required this.salePrice,
    required this.minPrice,
    this.id,
    this.sku,
    this.barcode,
    this.warrantyMonths,
    this.attributes = const {},
  });

  static const maxWarrantyMonths = 120;

  /// [minPrice] `null` — минимальная цена равна розничной: скидки нет.
  static Result<VariantDraft, CatalogFailure> create({
    required String name,
    required Money salePrice,
    String? id,
    Money? minPrice,
    String? sku,
    String? barcode,
    int? warrantyMonths,
    Map<String, Object?> attributes = const {},
  }) {
    final min = minPrice ?? salePrice;
    if (salePrice.isNegative || min.isNegative) {
      return const Err(ProductPriceInvalid());
    }
    if (min.currency != salePrice.currency || min > salePrice) {
      return const Err(MinPriceAboveSale());
    }
    if (warrantyMonths != null &&
        (warrantyMonths < 0 || warrantyMonths > maxWarrantyMonths)) {
      return const Err(WarrantyInvalid());
    }
    String? orNull(String? v) =>
        (v == null || v.trim().isEmpty) ? null : v.trim();
    return Ok(
      VariantDraft._(
        id: id,
        name: name.trim(),
        salePrice: salePrice,
        minPrice: min,
        sku: orNull(sku),
        barcode: orNull(barcode),
        warrantyMonths: warrantyMonths,
        attributes: Map.unmodifiable({
          for (final MapEntry(:key, :value) in attributes.entries)
            if (value != null && value != '') key: value,
        }),
      ),
    );
  }

  /// `null` — новый вариант.
  final String? id;
  final String name;
  final Money salePrice;
  final Money minPrice;
  final String? sku;
  final String? barcode;
  final int? warrantyMonths;
  final Map<String, Object?> attributes;
}

/// Товар в редакторе: новый или изменённый. Создаётся только через
/// [create], поэтому товар без названия или без вариантов не сохранить.
@immutable
final class ProductDraft {
  const new _({
    required this.name,
    required this.tracking,
    required this.variants,
    this.brand,
    this.categoryId,
  });

  /// Ограничение колонки `products.name` на сервере.
  static const maxNameLength = 300;

  static Result<ProductDraft, CatalogFailure> create({
    required String name,
    required ProductTracking tracking,
    required List<VariantDraft> variants,
    String? brand,
    String? categoryId,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Err(ProductNameEmpty());
    if (trimmed.length > maxNameLength) {
      return Err(ProductNameTooLong(trimmed.length));
    }
    if (variants.isEmpty) return const Err(NoVariants());
    // У нескольких вариантов название обязательно и уникально: иначе
    // продавец не отличит «128 ГБ» от «256 ГБ» в кассе.
    if (variants.length > 1) {
      final names = <String>{};
      for (final v in variants) {
        if (v.name.isEmpty) return const Err(VariantNameEmpty());
        if (!names.add(v.name.toLowerCase())) {
          return Err(VariantNameDuplicate(v.name));
        }
      }
    }
    final b = brand?.trim();
    return Ok(
      ProductDraft._(
        name: trimmed,
        brand: (b == null || b.isEmpty) ? null : b,
        categoryId: categoryId,
        tracking: tracking,
        variants: List.unmodifiable(variants),
      ),
    );
  }

  final String name;
  final String? brand;
  final String? categoryId;
  final ProductTracking tracking;
  final List<VariantDraft> variants;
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

final class MinPriceAboveSale extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Минимальная цена выше розничной';
}

final class WarrantyInvalid extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Гарантия вне 0..120 месяцев';
}

final class NoVariants extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'У товара нет вариантов';
}

final class VariantNameEmpty extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Пустое название варианта';
}

final class VariantNameDuplicate extends CatalogFailure {
  const new(this.name);

  final String name;

  @override
  String get debugMessage => 'Повтор варианта $name';
}

final class CategoryNameInvalid extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Название категории пустое или длиннее 200';
}

final class ProductNotFound extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Товара нет на устройстве';
}

/// Каталог меняют только владелец и администратор (так же решает RLS).
final class CatalogNotAllowed extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Нет прав менять каталог';
}

/// На устройстве нет организации пользователя: синхронизация ещё не прошла
/// или пользователя исключили.
final class CatalogNoOrganization extends CatalogFailure {
  const new();

  @override
  String get debugMessage => 'Нет активного членства в организации';
}
