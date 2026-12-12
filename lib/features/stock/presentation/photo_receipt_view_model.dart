import 'dart:ui' show Rect;

import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_receipt_view_model.g.dart';

enum PhotoImei { missing, ok, onHand, twice }

@immutable
final class PhotoReceiptState {
  const new({
    this.photoPath,
    this.marks = const [],
    this.variant,
    this.imeis = const [],
    this.imeiState = PhotoImei.missing,
    this.ready = const [],
    this.busy = false,
  });

  final String? photoPath;

  /// Где на снимке прочитанное, в долях его размера.
  final List<Rect> marks;
  final StockVariant? variant;

  /// Один или два номера одного телефона.
  final List<Imei> imeis;
  final PhotoImei imeiState;

  /// Телефоны прошлых снимков этого же прихода.
  final List<ReceiptLine> ready;
  final bool busy;

  bool get isComplete => variant != null && imeiState == PhotoImei.ok;

  PhotoReceiptState copyWith({StockVariant? variant, bool? busy}) =>
      PhotoReceiptState(
        photoPath: photoPath,
        marks: marks,
        variant: variant ?? this.variant,
        imeis: imeis,
        imeiState: imeiState,
        ready: ready,
        busy: busy ?? this.busy,
      );
}

/// Приход по фото коробки: телефон читает наклейку сам, без интернета.
@riverpod
class PhotoReceiptViewModel extends _$PhotoReceiptViewModel {
  @override
  PhotoReceiptState build() => const PhotoReceiptState();

  Future<void> read(Future<PhotoCodes?> Function() take) async {
    if (state.busy) return;
    state = state.copyWith(busy: true);
    try {
      final photo = await take();
      if (photo == null || !ref.mounted) return;
      final repo = ref.read(stockRepositoryProvider);
      final variant = await variantFromPhoto(repo, photo);
      final imeis = photo.imeis.take(2).toList();
      final check = await _check(imeis);
      if (!ref.mounted) return;
      state = PhotoReceiptState(
        photoPath: photo.path,
        marks: photo.marks(variant),
        variant: variant,
        imeis: imeis,
        imeiState: check,
        ready: state.ready,
      );
    } finally {
      if (ref.mounted && state.busy) state = state.copyWith(busy: false);
    }
  }

  Future<PhotoImei> _check(List<Imei> imeis) async {
    if (imeis.isEmpty) return PhotoImei.missing;
    final repo = ref.read(stockRepositoryProvider);
    for (final imei in imeis) {
      if (state.ready.any((l) => l.imei1 == imei || l.imei2 == imei)) {
        return PhotoImei.twice;
      }
      if (await repo.lookup(imei.value) case UnitMatch(:final unit)
          when unit.status.isOnHand) {
        return PhotoImei.onHand;
      }
    }
    return PhotoImei.ok;
  }

  void setVariant(StockVariant variant) =>
      state = state.copyWith(variant: variant);

  /// Текущий телефон готов: оставить в приходе и снимать следующий.
  void next({Money? cost}) {
    if (!state.isComplete) return;
    state = PhotoReceiptState(ready: _lines(cost));
  }

  List<ReceiptLine> _lines(Money? cost) => [
    ...state.ready,
    if (state.isComplete)
      ReceiptLine(
        variant: state.variant!,
        imei1: state.imeis.first,
        imei2: state.imeis.elementAtOrNull(1),
        unitCost: cost,
      ),
  ];

  /// Проводит все снятые телефоны одним документом. Сколько принято.
  Future<Result<int, StockFailure>> post({Money? cost}) async {
    final location = ref.read(currentLocationProvider);
    if (location == null) return const Err(NoWorkLocation());
    final lines = _lines(cost);
    state = state.copyWith(busy: true);
    final result = await ref
        .read(stockRepositoryProvider)
        .postReceipt(location, lines);
    if (ref.mounted) state = state.copyWith(busy: false);
    return switch (result) {
      Ok() => Ok(lines.length),
      Err(:final failure) => Err(failure),
    };
  }
}
