import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/domain/stock.dart';

/// Строка перемещения или списания: телефон целиком или штуки товара.
@immutable
final class MoveItem {
  const new({required this.variant, this.unitId, this.imei, this.qty = 1});

  final StockVariant variant;

  /// Телефон по IMEI. `null` — штучный товар.
  final String? unitId;
  final String? imei;
  final int qty;

  bool get isUnit => unitId != null;

  /// Ключ строки в списке: телефон один, штучный товар — одна строка.
  String get key => unitId ?? variant.variantId;

  MoveItem withQty(int value) =>
      MoveItem(variant: variant, unitId: unitId, imei: imei, qty: value);
}

/// Причина списания (`write_offs.reason`).
enum WriteOffReason {
  damaged('damaged'),
  defective('defective'),
  lost('lost'),
  personalUse('personal_use'),
  other('other');

  new(this.code);

  final String code;
}

/// Перемещение в пути, которое ждёт приёмки.
@immutable
final class IncomingTransfer {
  const new({
    required this.id,
    required this.fromName,
    required this.toLocationId,
    required this.toName,
    required this.count,
    required this.sentAt,
  });

  final String id;
  final String fromName;
  final String toLocationId;
  final String toName;
  final int count;
  final DateTime sentAt;
}

/// Позиция ревизии: телефон (ожидается 1) или штучный товар.
@immutable
final class CountItem {
  const new({
    required this.variant,
    required this.expected,
    this.counted = 0,
    this.unitId,
    this.imei,
  });

  final StockVariant variant;
  final int expected;
  final int counted;
  final String? unitId;
  final String? imei;

  String get key => unitId ?? variant.variantId;

  int get delta => counted - expected;

  /// Как строка выглядит в ревизии сейчас.
  CountStatus get status => switch (delta) {
    0 => CountStatus.matched,
    > 0 => CountStatus.extra,
    _ when counted == 0 => CountStatus.pending,
    _ => CountStatus.short,
  };

  CountItem withCounted(int value) => CountItem(
    variant: variant,
    expected: expected,
    counted: value < 0 ? 0 : value,
    unitId: unitId,
    imei: imei,
  );
}

/// Состояние строки ревизии.
enum CountStatus {
  /// Ещё не отмечено ни одной штуки.
  pending,

  /// Отмечено, но меньше, чем по учёту.
  short,

  /// Сходится с учётом.
  matched,

  /// Больше, чем по учёту.
  extra,
}

/// Сколько отмечено из ожидаемого: для полоски прогресса ревизии.
({int counted, int expected}) countProgress(List<CountItem> items) => (
  counted: items.fold(
    0,
    (sum, i) => sum + (i.counted < i.expected ? i.counted : i.expected),
  ),
  expected: items.fold(0, (sum, i) => sum + i.expected),
);

/// Итог ревизии в штуках и сомах по цене продажи.
@immutable
final class CountResult {
  const new({
    required this.shortageQty,
    required this.shortage,
    required this.surplusQty,
    required this.surplus,
  });

  factory fromItems(List<CountItem> items, Currency currency) {
    var shortQty = 0;
    var shortSum = 0;
    var plusQty = 0;
    var plusSum = 0;
    for (final item in items) {
      final d = item.delta;
      if (d < 0) {
        shortQty -= d;
        shortSum -= d * item.variant.salePrice.amountMinor;
      } else if (d > 0) {
        plusQty += d;
        plusSum += d * item.variant.salePrice.amountMinor;
      }
    }
    return CountResult(
      shortageQty: shortQty,
      shortage: Money(shortSum, currency),
      surplusQty: plusQty,
      surplus: Money(plusSum, currency),
    );
  }

  final int shortageQty;
  final Money shortage;
  final int surplusQty;
  final Money surplus;

  bool get matches => shortageQty == 0 && surplusQty == 0;
}

/// Ошибки складских документов.
sealed class StockOpsFailure extends Failure {
  const new();
}

final class OpsEmpty extends StockOpsFailure {
  const new();

  @override
  String get debugMessage => 'Нет строк';
}

final class OpsSameLocation extends StockOpsFailure {
  const new();

  @override
  String get debugMessage => 'Точка отправки и получения совпадают';
}

final class OpsUnitNotHere extends StockOpsFailure {
  const new();

  @override
  String get debugMessage => 'Телефона нет на складе этой точки';
}

final class OpsNotAllowed extends StockOpsFailure {
  const new();

  @override
  String get debugMessage => 'Только владелец или администратор';
}

/// Перемещение, списание, ревизия.
abstract interface class StockOpsRepository {
  /// Владелец или администратор: списание и ревизия доступны только им.
  Stream<bool> watchIsManager();

  /// Все точки организации — куда можно отправить товар.
  Stream<List<WorkLocation>> watchOrgLocations();

  /// Перемещения в пути в точки пользователя.
  Stream<List<IncomingTransfer>> watchIncoming();

  /// Телефоны модели на складе точки.
  Future<List<MoveItem>> unitsAt(String locationId, StockVariant variant);

  /// Строка по скану в точке: телефон по IMEI или товар по штрихкоду.
  Future<Result<MoveItem, StockOpsFailure>?> itemByCode(
    String locationId,
    String code,
  );

  Future<Result<String, StockOpsFailure>> sendTransfer(
    WorkLocation from,
    WorkLocation to,
    List<MoveItem> items,
  );

  Future<Result<String, StockOpsFailure>> receiveTransfer(
    IncomingTransfer transfer,
  );

  Future<Result<String, StockOpsFailure>> writeOff(
    WorkLocation location,
    WriteOffReason reason,
    List<MoveItem> items, {
    String? note,
  });

  /// Что должно быть на полке: телефоны поштучно и остатки товара.
  Future<List<CountItem>> countSheet(String locationId);

  Future<Result<String, StockOpsFailure>> postCount(
    WorkLocation location,
    List<CountItem> items,
  );
}
