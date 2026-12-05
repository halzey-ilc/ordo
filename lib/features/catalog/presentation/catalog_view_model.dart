import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/catalog/data/catalog_providers.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'catalog_view_model.g.dart';

/// Список товаров. Источник — локальная база, поэтому список обновляется
/// сам и при синхронизации, и при добавлении товара офлайн.
@riverpod
Stream<List<CatalogProduct>> catalogProducts(Ref ref) =>
    ref.watch(catalogRepositoryProvider).watchProducts();

@immutable
final class AddProductState {
  const new({this.isSaving = false, this.error});

  final bool isSaving;
  final CatalogFailure? error;
}

/// Форма нового товара: проверка ввода и сохранение.
@riverpod
class AddProductViewModel extends _$AddProductViewModel {
  @override
  AddProductState build() => const AddProductState();

  /// `true` — товар сохранён локально, форму можно закрыть.
  Future<bool> submit({
    required String name,
    required String price,
    required ProductTracking tracking,
  }) async {
    if (state.isSaving) return false;
    final parsed = _parsePrice(price);
    if (parsed == null) {
      state = const AddProductState(error: ProductPriceInvalid());
      return false;
    }
    final newProduct = NewProduct.create(
      name: name,
      tracking: tracking,
      price: parsed,
    );
    switch (newProduct) {
      case Err(:final failure):
        state = AddProductState(error: failure);
        return false;
      case Ok(value: final product):
        state = const AddProductState(isSaving: true);
        final result = await ref
            .read(catalogRepositoryProvider)
            .addProduct(product);
        if (!ref.mounted) return result.isOk;
        state = AddProductState(error: result.failureOrNull);
        return result.isOk;
    }
  }

  /// Цена вводится целыми сомами, пробелы между разрядами допустимы.
  static Money? _parsePrice(String input) {
    final digits = input.replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^\d{1,9}$').hasMatch(digits)) return null;
    return Money.major(int.parse(digits), Currency.kgs);
  }
}
