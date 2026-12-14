import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/domain/imei.dart';

/// Какое поле формы «Товар вручную» нужно поправить.
enum GoodsProblem {
  name,
  imei,
  imei2,
  price,
  minPrice,
  cost,
  warranty,

  /// Такой IMEI уже лежит на складе или в этом приходе.
  imeiTaken,

  /// Новый товар заводит только владелец или администратор.
  notAllowed,
  noLocation,
  failed,
}

final class GoodsFailure extends Failure {
  const new(this.problem);

  final GoodsProblem problem;

  @override
  String get debugMessage => 'Товар вручную: ${problem.name}';
}

/// Товар, введённый руками. Обязательны только название, цена и — у
/// телефона — IMEI, остальное можно дописать потом.
@immutable
final class GoodsDraft {
  const new _({
    required this.name,
    required this.qty,
    this.price,
    this.minPrice,
    this.cost,
    this.imei,
    this.imei2,
    this.variantName = '',
    this.brand,
    this.barcode,
    this.categoryId,
    this.warrantyMonths,
  });

  /// [known] — товар выбран из каталога: имя и цена продажи уже есть.
  static Result<GoodsDraft, GoodsFailure> create({
    required String name,
    required bool serial,
    String price = '',
    String cost = '',
    String imei = '',
    String imei2 = '',
    int qty = 1,
    bool known = false,
    String minPrice = '',
    String variantName = '',
    String brand = '',
    String barcode = '',
    String warranty = '',
    String? categoryId,
  }) {
    Err<GoodsDraft, GoodsFailure> bad(GoodsProblem p) => Err(GoodsFailure(p));
    if (!known && name.trim().isEmpty) return bad(GoodsProblem.name);

    Imei? first;
    Imei? second;
    if (serial) {
      first = Imei.parse(imei).valueOrNull;
      if (first == null) return bad(GoodsProblem.imei);
      if (imei2.trim().isNotEmpty) {
        second = Imei.parse(imei2).valueOrNull;
        if (second == null || second == first) return bad(GoodsProblem.imei2);
      }
    }

    Money? sale;
    Money? min;
    if (!known) {
      sale = parseSom(price);
      if (sale == null) return bad(GoodsProblem.price);
      if (minPrice.trim().isNotEmpty) {
        min = parseSom(minPrice);
        if (min == null || min > sale) return bad(GoodsProblem.minPrice);
      }
    }
    Money? unitCost;
    if (cost.trim().isNotEmpty) {
      unitCost = parseSom(cost);
      if (unitCost == null) return bad(GoodsProblem.cost);
    }
    int? months;
    if (warranty.trim().isNotEmpty) {
      months = int.tryParse(warranty.trim());
      if (months == null || months < 0 || months > 120) {
        return bad(GoodsProblem.warranty);
      }
    }
    String? text(String v) => v.trim().isEmpty ? null : v.trim();
    return Ok(
      GoodsDraft._(
        name: name.trim(),
        qty: serial || qty < 1 ? 1 : qty,
        price: sale,
        minPrice: min,
        cost: unitCost,
        imei: first,
        imei2: second,
        variantName: variantName.trim(),
        brand: text(brand),
        barcode: text(barcode),
        categoryId: categoryId,
        warrantyMonths: months,
      ),
    );
  }

  final String name;
  final int qty;

  /// `null` — товар из каталога, цена там.
  final Money? price;
  final Money? minPrice;
  final Money? cost;
  final Imei? imei;
  final Imei? imei2;
  final String variantName;
  final String? brand;
  final String? barcode;
  final String? categoryId;
  final int? warrantyMonths;
}
