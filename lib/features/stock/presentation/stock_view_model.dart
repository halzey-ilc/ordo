import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stock_view_model.g.dart';

@Riverpod(keepAlive: true)
Stream<List<WorkLocation>> workLocations(Ref ref) =>
    ref.watch(stockRepositoryProvider).watchWorkLocations();

/// Точка, в которой сейчас работает пользователь. По умолчанию — первая.
@Riverpod(keepAlive: true)
class CurrentLocation extends _$CurrentLocation {
  @override
  WorkLocation? build() {
    final locations = ref.watch(workLocationsProvider).value ?? const [];
    if (locations.isEmpty) return null;
    final previous = stateOrNull;
    return locations.firstWhere(
      (l) => l.id == previous?.id,
      orElse: () => locations.first,
    );
  }

  // Сеттер здесь нельзя: у Notifier всё публичное — только через state.
  // ignore: use_setters_to_change_properties
  void select(WorkLocation location) => state = location;
}

@riverpod
Stream<bool> seesCosts(Ref ref) =>
    ref.watch(stockRepositoryProvider).watchSeesCosts();

/// Последний курс доллара организации: подсказка в приходе.
@riverpod
Stream<FxRate?> usdRate(Ref ref) =>
    ref.watch(stockRepositoryProvider).watchRate(Currency.usd);

@riverpod
Stream<SerialUnit?> serialUnit(Ref ref, String unitId) =>
    ref.watch(stockRepositoryProvider).watchUnit(unitId);

/// Режим камеры в приходе.
enum ScanMode { barcode, imei }

/// Что показывает карточка под камерой.
sealed class ReceiptPrompt {
  const new();
}

/// Найден штучный товар: выбрать количество и добавить.
final class AddQuantityPrompt extends ReceiptPrompt {
  const new(this.variant, {this.qty = 1});

  final StockVariant variant;
  final int qty;
}

/// Новый IMEI, но модель не выбрана.
final class PickModelPrompt extends ReceiptPrompt {
  const new(this.imei);

  final Imei imei;
}

/// Код не найден в каталоге.
final class UnknownPrompt extends ReceiptPrompt {
  const new(this.code);

  final String code;
}

/// Повод остановить серию: дубль, неверный IMEI.
final class ErrorPrompt extends ReceiptPrompt {
  const new(this.reason, {this.imei});

  final ReceiptError reason;
  final Imei? imei;
}

enum ReceiptError { imeiInStock, imeiInBatch, badImei, serialNeedsModel }

@immutable
final class ReceiptState {
  const new({
    this.lines = const [],
    this.model,
    this.prompt,
    this.mode = ScanMode.barcode,
    this.isPosting = false,
    this.lastAdded,
    this.currency = Currency.kgs,
    this.rate,
  });

  final List<ReceiptLine> lines;

  /// Валюта закупочных цен прихода.
  final Currency currency;

  /// Курс [currency] к сому. Без него долларовый приход не провести.
  final FxRate? rate;

  /// Можно проводить: в сомах — всегда, в долларах — с курсом.
  bool get hasRate => currency == Currency.kgs || rate?.from == currency;

  /// Модель для серии IMEI: каждый новый IMEI становится телефоном этой
  /// модели без лишних нажатий.
  final StockVariant? model;
  final ReceiptPrompt? prompt;
  final ScanMode mode;
  final bool isPosting;

  /// Последняя добавленная строка — для подсветки «добавлено».
  final String? lastAdded;

  int get count => lines.fold(0, (sum, l) => sum + l.qty);

  ReceiptState copyWith({
    List<ReceiptLine>? lines,
    StockVariant? model,
    bool clearModel = false,
    ReceiptPrompt? prompt,
    bool clearPrompt = false,
    ScanMode? mode,
    bool? isPosting,
    String? lastAdded,
    Currency? currency,
    FxRate? rate,
    bool clearRate = false,
  }) => ReceiptState(
    currency: currency ?? this.currency,
    lines: lines ?? this.lines,
    model: clearModel ? null : model ?? this.model,
    prompt: clearPrompt ? null : prompt ?? this.prompt,
    mode: mode ?? this.mode,
    isPosting: isPosting ?? this.isPosting,
    lastAdded: lastAdded ?? this.lastAdded,
    rate: clearRate ? null : rate ?? this.rate,
  );
}

/// Сигнал экрану: звук и вибрация после скана.
enum ScanFeedback { added, attention, error }

/// Приход: серия сканов, строки, проведение.
@riverpod
class ReceiptViewModel extends _$ReceiptViewModel {
  @override
  ReceiptState build() => const ReceiptState();

  void setMode(ScanMode mode) =>
      state = state.copyWith(mode: mode, clearPrompt: true);

  void dismissPrompt() => state = state.copyWith(clearPrompt: true);

  void setModel(StockVariant model) {
    state = state.copyWith(model: model, mode: ScanMode.imei);
    if (state.prompt case PickModelPrompt(:final imei)) {
      _addImei(imei, model);
    } else {
      state = state.copyWith(clearPrompt: true);
    }
  }

  /// Обработка скана или ручного ввода. Возвращает сигнал для экрана.
  Future<ScanFeedback> onCode(String code) async {
    final match = await ref.read(stockRepositoryProvider).lookup(code);
    if (!ref.mounted) return ScanFeedback.error;
    switch (match) {
      case VariantMatch(:final variant) when variant.isSerial:
        // Штрихкод коробки телефона: запоминаем модель, дальше IMEI.
        state = state.copyWith(
          model: variant,
          mode: ScanMode.imei,
          clearPrompt: true,
        );
        return ScanFeedback.attention;
      case VariantMatch(:final variant):
        state = state.copyWith(prompt: AddQuantityPrompt(variant));
        return ScanFeedback.attention;
      case UnitMatch(:final unit) when unit.status.isOnHand:
        final imei = Imei.parse(unit.imei1 ?? '').valueOrNull;
        state = state.copyWith(
          prompt: ErrorPrompt(ReceiptError.imeiInStock, imei: imei),
        );
        return ScanFeedback.error;
      case UnitMatch(:final unit):
        // Проданный телефон вернулся (trade-in через приход): та же модель.
        final imei = Imei.parse(unit.imei1 ?? '').valueOrNull;
        if (imei == null) return ScanFeedback.error;
        return _addImei(imei, state.model ?? unit.variant);
      case NewImei(:final imei):
        final model = state.model;
        if (model == null) {
          state = state.copyWith(prompt: PickModelPrompt(imei));
          return ScanFeedback.attention;
        }
        return _addImei(imei, model);
      case UnknownCode(:final code):
        if (state.mode == ScanMode.imei) {
          state = state.copyWith(
            prompt: const ErrorPrompt(ReceiptError.badImei),
          );
          return ScanFeedback.error;
        }
        state = state.copyWith(prompt: UnknownPrompt(code));
        return ScanFeedback.attention;
    }
  }

  /// IMEI с наклейки. Два IMEI при выбранной модели — один телефон с
  /// двумя SIM (так печатают на коробке); иначе каждый IMEI — как скан.
  Future<ScanFeedback> onImeis(List<Imei> imeis) async {
    final model = state.model;
    if (imeis.length == 2 && model != null) {
      final repo = ref.read(stockRepositoryProvider);
      for (final imei in imeis) {
        final match = await repo.lookup(imei.value);
        if (!ref.mounted) return ScanFeedback.error;
        if (match case UnitMatch(:final unit) when unit.status.isOnHand) {
          state = state.copyWith(
            prompt: ErrorPrompt(ReceiptError.imeiInStock, imei: imei),
          );
          return ScanFeedback.error;
        }
      }
      return _addImei(imeis.first, model, imei2: imeis.last);
    }
    var result = ScanFeedback.added;
    for (final imei in imeis) {
      result = await onCode(imei.value);
      if (result == ScanFeedback.error || !ref.mounted) return result;
    }
    return result;
  }

  ScanFeedback _addImei(Imei imei, StockVariant model, {Imei? imei2}) {
    final inBatch = state.lines.any(
      (l) => [imei, ?imei2].any((i) => l.imei1 == i || l.imei2 == i),
    );
    if (inBatch) {
      state = state.copyWith(
        prompt: ErrorPrompt(ReceiptError.imeiInBatch, imei: imei),
      );
      return ScanFeedback.error;
    }
    state = state.copyWith(
      lines: [
        ...state.lines,
        ReceiptLine(variant: model, imei1: imei, imei2: imei2),
      ],
      model: model,
      clearPrompt: true,
      lastAdded: imei.value,
    );
    return ScanFeedback.added;
  }

  void setPromptQty(int qty) {
    if (state.prompt case AddQuantityPrompt(:final variant)) {
      state = state.copyWith(
        prompt: AddQuantityPrompt(variant, qty: qty < 1 ? 1 : qty),
      );
    }
  }

  /// Добавляет штучный товар из карточки. [unitCost] — закупка, сом.
  void addQuantity({Money? unitCost}) {
    if (state.prompt case AddQuantityPrompt(:final variant, :final qty)) {
      final index = state.lines.indexWhere(
        (l) => !l.variant.isSerial && l.variant.variantId == variant.variantId,
      );
      final lines = [...state.lines];
      if (index >= 0) {
        lines[index] = lines[index].copyWith(
          qty: lines[index].qty + qty,
          unitCost: unitCost,
        );
      } else {
        lines.add(ReceiptLine(variant: variant, qty: qty, unitCost: unitCost));
      }
      state = state.copyWith(
        lines: lines,
        clearPrompt: true,
        lastAdded: variant.variantId,
      );
    }
  }

  /// Закупка для всех телефонов одной модели в приходе.
  void setModelCost(String variantId, Money? cost) {
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.variant.variantId == variantId)
            ReceiptLine(
              variant: line.variant,
              qty: line.qty,
              imei1: line.imei1,
              imei2: line.imei2,
              condition: line.condition,
              batteryPct: line.batteryPct,
              unitCost: cost,
            )
          else
            line,
      ],
    );
  }

  /// Курс доллара к сому, введённый или подставленный. `null` — ввод
  /// не курс: провести долларовый приход нельзя, пока не исправят.
  void setRate(FxRate? rate) =>
      state = state.copyWith(rate: rate, clearRate: rate == null);

  /// Валюта закупки. [latest] — последний курс организации, подставляется,
  /// если курс ещё не введён. Цены строк в прежней валюте сбрасываются:
  /// пересчитывать их молча опасно.
  void setCurrency(Currency currency, {FxRate? latest}) {
    if (currency == state.currency) return;
    state = state.copyWith(
      currency: currency,
      rate: currency == Currency.kgs ? null : state.rate ?? latest,
      clearRate: currency == Currency.kgs,
      lines: [
        for (final line in state.lines)
          if (line.unitCost != null && line.unitCost!.currency != currency)
            ReceiptLine(
              variant: line.variant,
              qty: line.qty,
              imei1: line.imei1,
              imei2: line.imei2,
              condition: line.condition,
              batteryPct: line.batteryPct,
            )
          else
            line,
      ],
    );
  }

  void removeLine(int index) {
    final lines = [...state.lines]..removeAt(index);
    state = state.copyWith(lines: lines);
  }

  /// `true` — приход проведён, экран можно закрыть.
  Future<Result<String, StockFailure>> post() async {
    final location = ref.read(currentLocationProvider);
    if (location == null) return const Err(NoWorkLocation());
    if (state.isPosting) return const Err(ReceiptEmpty());
    state = state.copyWith(isPosting: true);
    final result = await ref
        .read(stockRepositoryProvider)
        .postReceipt(
          location,
          state.lines,
          rate: state.currency == Currency.kgs ? null : state.rate,
        );
    if (!ref.mounted) return result;
    state = result.isOk
        ? ReceiptState(currency: state.currency, rate: state.rate)
        : state.copyWith(isPosting: false);
    return result;
  }
}

@riverpod
Stream<List<UnitEvent>> unitHistory(Ref ref, String unitId) =>
    ref.watch(stockRepositoryProvider).watchUnitHistory(unitId);
