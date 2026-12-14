import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/goods_draft.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'goods_form_view_model.g.dart';

final _log = Logger('goods');

@immutable
final class GoodsFormState {
  const new({this.suggestions = const [], this.problem, this.busy = false});

  /// Похожие товары каталога: выбрать быстрее, чем завести второй такой же.
  final List<StockVariant> suggestions;
  final GoodsProblem? problem;
  final bool busy;
}

/// Форма «Товар вручную»: подсказывает из каталога, заводит новый товар и
/// отдаёт готовую строку прихода.
@riverpod
class GoodsFormViewModel extends _$GoodsFormViewModel {
  @override
  GoodsFormState build() => const GoodsFormState();

  static const _maxSuggestions = 4;

  /// Номер последнего поиска: медленный ответ не затирает свежий.
  var _search = 0;

  Future<void> suggest(String query, {required bool serial}) async {
    final search = ++_search;
    final text = query.trim();
    final found = text.length < 2
        ? const <StockVariant>[]
        : await ref
              .read(stockRepositoryProvider)
              .searchVariants(text, serial: serial);
    if (!ref.mounted || search != _search) return;
    state = GoodsFormState(
      problem: state.problem,
      suggestions: found.take(_maxSuggestions).toList(),
      busy: state.busy,
    );
  }

  void clearProblem() {
    if (state.problem == null) return;
    state = GoodsFormState(suggestions: state.suggestions, busy: state.busy);
  }

  /// [known] — товар выбран из подсказок. `null` в ответ — есть ошибка,
  /// она в состоянии.
  Future<ReceiptLine?> submit(
    Result<GoodsDraft, GoodsFailure> input, {
    required bool serial,
    StockVariant? known,
  }) async {
    if (state.busy) return null;
    final draft = input.valueOrNull;
    if (draft == null) return _fail(input.failureOrNull!.problem);
    state = const GoodsFormState(busy: true);
    try {
      final stock = ref.read(stockRepositoryProvider);
      for (final imei in [?draft.imei, ?draft.imei2]) {
        final match = await stock.lookup(imei.value);
        if (!ref.mounted) return null;
        if (match case UnitMatch(:final unit) when unit.status.isOnHand) {
          return _fail(GoodsProblem.imeiTaken);
        }
      }
      final variant =
          known ??
          await _sameInCatalog(draft, serial: serial) ??
          await _create(draft, serial: serial);
      if (variant == null || !ref.mounted) return null;
      state = const GoodsFormState();
      return ReceiptLine(
        variant: variant,
        qty: draft.qty,
        imei1: draft.imei,
        imei2: draft.imei2,
        unitCost: draft.cost,
      );
    } on Object catch (error, stack) {
      _log.severe('Товар не добавлен', error, stack);
      return ref.mounted ? _fail(GoodsProblem.failed) : null;
    }
  }

  /// Сразу на склад, без списка прихода.
  Future<bool> post(ReceiptLine line) async {
    final location = ref.read(currentLocationProvider);
    if (location == null) {
      _fail(GoodsProblem.noLocation);
      return false;
    }
    final result = await ref.read(stockRepositoryProvider).postReceipt(
      location,
      [line],
    );
    if (!ref.mounted) return result.isOk;
    if (result.failureOrNull case final failure?) {
      _fail(
        failure is ImeiInStock ? GoodsProblem.imeiTaken : GoodsProblem.failed,
      );
      return false;
    }
    return true;
  }

  /// Набрали название, которое уже есть: второй такой же товар не нужен.
  Future<StockVariant?> _sameInCatalog(
    GoodsDraft draft, {
    required bool serial,
  }) async {
    final found = await ref
        .read(stockRepositoryProvider)
        .searchVariants(draft.name, serial: serial);
    final name = draft.name.toLowerCase();
    final variant = draft.variantName.toLowerCase();
    return found
        .where(
          (v) =>
              v.productName.toLowerCase() == name &&
              v.variantName.toLowerCase() == variant &&
              v.salePrice == draft.price,
        )
        .firstOrNull;
  }

  Future<StockVariant?> _create(
    GoodsDraft draft, {
    required bool serial,
  }) async {
    final price = draft.price!;
    final variant = VariantDraft.create(
      name: draft.variantName,
      salePrice: price,
      minPrice: draft.minPrice,
      barcode: draft.barcode,
      warrantyMonths: draft.warrantyMonths,
    ).valueOrNull;
    final product = variant == null
        ? null
        : ProductDraft.create(
            name: draft.name,
            brand: draft.brand,
            categoryId: draft.categoryId,
            tracking: serial
                ? ProductTracking.serial
                : ProductTracking.quantity,
            variants: [variant],
          ).valueOrNull;
    if (product == null) return _fail(GoodsProblem.name);
    final catalog = ref.read(catalogRepositoryProvider);
    final saved = await catalog.saveProduct(product);
    if (!ref.mounted) return null;
    final id = saved.valueOrNull;
    if (id == null) {
      return _fail(
        saved.failureOrNull is CatalogNotAllowed
            ? GoodsProblem.notAllowed
            : GoodsProblem.failed,
      );
    }
    final details = await catalog.watchProduct(id).first;
    if (!ref.mounted) return null;
    final row = details?.variants.firstOrNull;
    if (details == null || row == null) return _fail(GoodsProblem.failed);
    return StockVariant(
      variantId: row.id,
      productId: id,
      productName: details.name,
      variantName: row.name,
      isSerial: serial,
      salePrice: row.salePrice,
      minPrice: row.minPrice,
      barcode: row.barcode,
      warrantyMonths: row.warrantyMonths,
    );
  }

  Null _fail(GoodsProblem problem) {
    state = GoodsFormState(suggestions: state.suggestions, problem: problem);
    return null;
  }
}
