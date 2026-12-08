import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/domain/stock.dart';

/// Склад: точки, поиск по коду, приход, телефоны по IMEI.
abstract interface class StockRepository {
  /// Точки, где пользователь может работать: все для владельца и
  /// администратора, назначенные — для продавца.
  Stream<List<WorkLocation>> watchWorkLocations();

  /// Штрихкод товара или IMEI телефона.
  Future<ScanMatch> lookup(String code);

  /// Варианты по названию, штрихкоду или артикулу — для ручного выбора.
  Future<List<StockVariant>> searchVariants(String query, {bool? serial});

  Stream<SerialUnit?> watchUnit(String unitId);

  /// История телефона, от старых событий к новым.
  Stream<List<UnitEvent>> watchUnitHistory(String unitId);

  /// Остаток варианта в точке (у телефонов — штук на складе).
  Stream<int> watchQty(String locationId, String variantId);

  /// Может ли пользователь вводить и видеть закупочные цены.
  Stream<bool> watchSeesCosts();

  /// Последний курс организации из [from] в сомы: подсказка для закупки.
  Stream<FxRate?> watchRate(Currency from);

  /// Проводит приход: на устройстве сразу, на сервер — одним документом.
  /// [rate] — закупка в валюте поставщика (доллары) по этому курсу: тогда
  /// закупочные цены строк в [FxRate.from]. Возвращает id прихода.
  Future<Result<String, StockFailure>> postReceipt(
    WorkLocation location,
    List<ReceiptLine> lines, {
    FxRate? rate,
  });
}
