import 'package:meta/meta.dart';
import 'package:ordo/features/market/domain/market.dart';

/// Адрес внутри торгового центра, разобранный из строки точки:
/// «ЦУМ, 2 этаж, место 45».
@immutable
final class MallAddress {
  const new({required this.building, this.floor, this.unit});

  factory parse(String address) {
    final floor = RegExp(
      r'(\d+)\s*[-‑]?\s*(?:й\s*)?этаж',
      caseSensitive: false,
    ).firstMatch(address);
    final unit = RegExp(
      r'(?:бутик|место|павильон|отдел|контейнер|секция|№)\s*№?\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(address);
    return MallAddress(
      building: address.split(RegExp('[,·;]')).first.trim(),
      floor: floor == null ? null : int.parse(floor.group(1)!),
      unit: unit == null ? null : int.parse(unit.group(1)!),
    );
  }

  final String building;

  /// `null` — этаж в адресе не указан.
  final int? floor;

  /// Номер бутика, места или павильона.
  final int? unit;
}

/// Магазин на схеме здания.
@immutable
final class MallShop {
  const new({
    required this.orgId,
    required this.locationId,
    required this.name,
    required this.address,
    required this.offers,
  });

  final String orgId;
  final String locationId;
  final String name;
  final MallAddress address;

  /// Что есть в точке, дешёвые первыми.
  final List<MarketOffer> offers;

  /// Чем магазин интересен на карте: телефоном, а не стеклом за 600.
  MarketOffer get headline =>
      offers.firstWhere((o) => o.isSerial, orElse: () => offers.first);

  int get floor => address.floor ?? 1;

  bool matches(String query) {
    final text = '$name ${address.unit ?? ''}'.toLowerCase();
    return query.toLowerCase().split(RegExp(r'\s+')).every(text.contains);
  }
}

/// Здание с магазинами.
@immutable
final class Mall {
  const new({required this.name, required this.shops});

  /// Здания из витрин: где магазинов больше, те первыми.
  static List<Mall> from(List<MarketOffer> offers) {
    final byPlace = <String, List<MarketOffer>>{};
    for (final offer in offers) {
      (byPlace[offer.locationId] ??= []).add(offer);
    }
    final malls = <String, List<MallShop>>{};
    for (final list in byPlace.values) {
      list.sort((a, b) => a.price.compareTo(b.price));
      final first = list.first;
      final address = MallAddress.parse(
        first.locationAddress ?? first.locationName,
      );
      if (address.building.isEmpty) continue;
      (malls[address.building] ??= []).add(
        MallShop(
          orgId: first.orgId,
          locationId: first.locationId,
          name: first.shopName,
          address: address,
          offers: list,
        ),
      );
    }
    return [
      for (final MapEntry(:key, :value) in malls.entries)
        Mall(
          name: key,
          shops: value
            ..sort(
              (a, b) => (a.address.unit ?? 1 << 30).compareTo(
                b.address.unit ?? 1 << 30,
              ),
            ),
        ),
    ]..sort((a, b) => b.shops.length.compareTo(a.shops.length));
  }

  final String name;

  /// По номерам бутиков.
  final List<MallShop> shops;

  List<MallShop> onFloor(int floor) => [
    for (final s in shops)
      if (s.floor == floor) s,
  ];

  /// Этажей на схеме: сколько видно из адресов магазинов.
  int get floors => shops.fold(1, (max, s) => s.floor > max ? s.floor : max);
}
