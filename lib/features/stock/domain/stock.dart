import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/domain/imei.dart';

/// Состояние телефона (`serial_units.condition`).
enum UnitCondition {
  newUnit('new'),
  used('used'),
  refurbished('refurbished');

  new(this.code);

  final String code;

  static UnitCondition fromCode(String? code) => values.firstWhere(
    (c) => c.code == code,
    orElse: () => UnitCondition.newUnit,
  );
}

/// Статус единицы (`serial_units.status`).
enum UnitStatus {
  inStock('in_stock'),
  reserved('reserved'),
  inTransfer('in_transfer'),
  sold('sold'),
  writtenOff('written_off'),
  returnedToSupplier('returned_to_supplier');

  new(this.code);

  final String code;

  bool get isOnHand =>
      this == inStock || this == reserved || this == inTransfer;

  static UnitStatus fromCode(String? code) => values.firstWhere(
    (s) => s.code == code,
    orElse: () => UnitStatus.inStock,
  );
}

/// Точка, где работает пользователь.
@immutable
final class WorkLocation {
  const new({required this.id, required this.orgId, required this.name});

  final String id;
  final String orgId;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is WorkLocation && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Вариант товара для прихода и кассы.
@immutable
final class StockVariant {
  const new({
    required this.variantId,
    required this.productId,
    required this.productName,
    required this.variantName,
    required this.isSerial,
    required this.salePrice,
    required this.minPrice,
    this.barcode,
    this.warrantyMonths,
    this.photoPath,
  });

  final String variantId;
  final String productId;
  final String productName;
  final String variantName;
  final bool isSerial;
  final Money salePrice;
  final Money minPrice;
  final String? barcode;
  final int? warrantyMonths;

  /// Фото товара в хранилище. `null` — не добавлено.
  final String? photoPath;

  /// «iPhone 15 · 128 ГБ, чёрный».
  String get title =>
      variantName.isEmpty ? productName : '$productName · $variantName';
}

/// Телефон на складе (или проданный).
@immutable
final class SerialUnit {
  const new({
    required this.id,
    required this.variant,
    required this.locationId,
    required this.locationName,
    required this.status,
    required this.condition,
    required this.receivedAt,
    this.imei1,
    this.imei2,
    this.serialNumber,
    this.batteryPct,
    this.cost,
  });

  final String id;
  final StockVariant variant;
  final String locationId;
  final String locationName;
  final UnitStatus status;
  final UnitCondition condition;
  final DateTime receivedAt;
  final String? imei1;
  final String? imei2;
  final String? serialNumber;
  final int? batteryPct;

  /// Себестоимость. `null` — пользователь её не видит или она не внесена.
  final Money? cost;
}

/// Что нашлось по отсканированному коду.
sealed class ScanMatch {
  const new();
}

/// Штрихкод товара из каталога.
final class VariantMatch extends ScanMatch {
  const new(this.variant);

  final StockVariant variant;
}

/// IMEI телефона, который уже есть в базе.
final class UnitMatch extends ScanMatch {
  const new(this.unit);

  final SerialUnit unit;
}

/// Новый IMEI: телефона ещё нет на складе.
final class NewImei extends ScanMatch {
  const new(this.imei);

  final Imei imei;
}

/// Код не узнали.
final class UnknownCode extends ScanMatch {
  const new(this.code);

  final String code;
}

/// Строка прихода.
@immutable
final class ReceiptLine {
  const new({
    required this.variant,
    this.qty = 1,
    this.imei1,
    this.imei2,
    this.condition = UnitCondition.newUnit,
    this.batteryPct,
    this.unitCost,
  });

  final StockVariant variant;
  final int qty;
  final Imei? imei1;
  final Imei? imei2;
  final UnitCondition condition;
  final int? batteryPct;

  /// Закупка за штуку. Вводит только владелец или администратор.
  final Money? unitCost;

  ReceiptLine copyWith({int? qty, Money? unitCost}) => ReceiptLine(
    variant: variant,
    qty: qty ?? this.qty,
    imei1: imei1,
    imei2: imei2,
    condition: condition,
    batteryPct: batteryPct,
    unitCost: unitCost ?? this.unitCost,
  );
}

/// Ошибки склада.
sealed class StockFailure extends Failure {
  const new();
}

final class ReceiptEmpty extends StockFailure {
  const new();

  @override
  String get debugMessage => 'В приходе нет строк';
}

/// IMEI уже на складе (или дважды в одном приходе).
final class ImeiInStock extends StockFailure {
  const new(this.imei);

  final Imei imei;

  @override
  String get debugMessage => 'IMEI $imei уже на складе';
}

final class SerialNeedsImei extends StockFailure {
  const new();

  @override
  String get debugMessage => 'Телефон без IMEI';
}

final class NoWorkLocation extends StockFailure {
  const new();

  @override
  String get debugMessage => 'Нет точки для работы';
}

/// Что происходило с телефоном.
enum UnitEventKind {
  received,
  tradeIn,
  transferSent,
  transferReceived,
  sold,
  returned,

  /// Бронь Маркета на этот телефон.
  booked,

  /// Бронь Маркета на такую же модель.
  bookedModel,
}

/// Событие в истории телефона (F-06b): приход, trade-in, перемещение,
/// продажа, возврат. Собирается из документов, которые есть на устройстве.
@immutable
final class UnitEvent {
  const new({
    required this.kind,
    required this.at,
    this.amount,
    this.place,
    this.person,
    this.supplier,
    this.note,
  });

  final UnitEventKind kind;
  final DateTime at;

  /// Цена продажи, сумма возврата или оценка trade-in.
  final Money? amount;

  /// Точка: куда пришёл, откуда и куда переехал.
  final String? place;

  /// Покупатель, сдавший телефон в trade-in или сотрудник, который принял
  /// либо отправил.
  final String? person;

  /// От кого пришёл.
  final String? supplier;

  /// Номер накладной или код брони.
  final String? note;

  UnitEvent copyWith({String? person, String? supplier, String? note}) =>
      UnitEvent(
        kind: kind,
        at: at,
        amount: amount,
        place: place,
        person: person ?? this.person,
        supplier: supplier ?? this.supplier,
        note: note ?? this.note,
      );

  @override
  bool operator ==(Object other) =>
      other is UnitEvent &&
      other.kind == kind &&
      other.at == at &&
      other.amount == amount &&
      other.place == place &&
      other.person == person &&
      other.supplier == supplier &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(kind, at, amount, place, person, supplier, note);
}
