import 'dart:async';

import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/scan_reader.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/unit_story.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stock_view_model.g.dart';

final _log = Logger('stock');

@Riverpod(keepAlive: true)
Stream<List<WorkLocation>> workLocations(Ref ref) =>
    ref.watch(stockRepositoryProvider).watchWorkLocations();

/// Последняя точка с прошлого запуска. Не прочиталась — касса всё равно
/// откроется, просто в первой точке.
@Riverpod(keepAlive: true)
Future<String?> lastLocationId(Ref ref) async {
  try {
    return await ref.watch(stockRepositoryProvider).lastLocationId();
  } on Object catch (error, stack) {
    _log.warning('Последняя точка не прочитана', error, stack);
    return null;
  }
}

/// Точка, в которой сейчас работает пользователь: выбранная, иначе
/// последняя с прошлого запуска, иначе первая.
@Riverpod(keepAlive: true)
class CurrentLocation extends _$CurrentLocation {
  @override
  WorkLocation? build() {
    final locations = ref.watch(workLocationsProvider).value ?? const [];
    final last = ref.watch(lastLocationIdProvider);
    // Пока не знаем прошлую точку, чужую не подставляем: продажа ушла бы
    // не с того склада.
    if (locations.isEmpty || last.isLoading) return null;
    final id = stateOrNull?.id ?? last.value;
    return locations.firstWhere(
      (l) => l.id == id,
      orElse: () => locations.first,
    );
  }

  void select(WorkLocation location) {
    state = location;
    unawaited(_remember(location.id));
  }

  Future<void> _remember(String id) async {
    try {
      await ref.read(stockRepositoryProvider).rememberLocation(id);
    } on Object catch (error, stack) {
      _log.warning('Точка не запомнена', error, stack);
    }
  }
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

/// Вопрос, на который отвечает карточка под камерой.
sealed class ReceiptPrompt {
  const new();
}

/// Новый IMEI, но модель не выбрана.
final class PickModelPrompt extends ReceiptPrompt {
  const new(this.imei, {this.imei2, this.barcode, this.more = const []});

  final Imei imei;

  /// Вторая SIM того же телефона.
  final Imei? imei2;

  /// Штрихкод с коробки, которого в каталоге нет: уйдёт в новый товар.
  final String? barcode;

  /// Остальные IMEI с фото накладной: ждут ту же модель.
  final List<Imei> more;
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

enum ReceiptError { imeiInStock, imeiInBatch, badImei, manyPhones }

@immutable
final class ReceiptState {
  const new({
    this.lines = const [],
    this.model,
    this.prompt,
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
    isPosting: isPosting ?? this.isPosting,
    lastAdded: lastAdded ?? this.lastAdded,
    rate: clearRate ? null : rate ?? this.rate,
  );
}

/// Сигнал экрану: звук и вибрация после скана.
enum ScanFeedback { added, attention, error }

/// Приход: серия сканов, строки, проведение. Живёт, пока открыто
/// приложение: вышли ответить покупателю — начатый список на месте.
@Riverpod(keepAlive: true)
class ReceiptViewModel extends _$ReceiptViewModel {
  @override
  ReceiptState build() {
    // Вышли из аккаунта или сменили магазин: чужой список не остаётся.
    ref.listen(currentLocationProvider, (previous, next) {
      if (previous != null && previous.orgId != next?.orgId) {
        state = const ReceiptState();
      }
    });
    return const ReceiptState();
  }

  void dismissPrompt() => state = state.copyWith(clearPrompt: true);

  void setModel(StockVariant model) {
    state = state.copyWith(model: model);
    if (state.prompt case PickModelPrompt(
      :final imei,
      :final imei2,
      :final more,
    )) {
      _addImei(imei, model, imei2: imei2);
      for (final i in more) {
        _addImei(i, model);
      }
    } else {
      state = state.copyWith(clearPrompt: true);
    }
  }

  /// Коробка с камеры: штрихкод говорит модель, IMEI — какой именно
  /// телефон. `null` — добавить нечего, экран молчит.
  Future<ScanFeedback?> onRead(ScanRead read) async {
    if (read.hasManyPhones) {
      state = state.copyWith(
        prompt: const ErrorPrompt(ReceiptError.manyPhones),
      );
      return ScanFeedback.error;
    }
    final repo = ref.read(stockRepositoryProvider);
    final code = read.barcode;
    final match = code == null ? null : await repo.lookup(code);
    if (!ref.mounted) return null;
    final boxModel = switch (match) {
      VariantMatch(:final variant) when variant.isSerial => variant,
      _ => null,
    };
    if (read.companion case final companion?) {
      if (boxModel != null) _changeModel(companion, boxModel);
      if (read.imeis.length == 1) {
        await _attachSecond(companion, read.imeis.single);
      }
      return null;
    }
    if (read.imeis.isEmpty) return await onCode(read.best);

    StockVariant? returned;
    for (final imei in read.imeis) {
      final known = await repo.lookup(imei.value);
      if (!ref.mounted) return null;
      if (known case UnitMatch(:final unit)) {
        if (unit.status.isOnHand) {
          state = state.copyWith(
            prompt: ErrorPrompt(ReceiptError.imeiInStock, imei: imei),
          );
          return ScanFeedback.error;
        }
        // Проданный телефон вернулся: модель уже известна.
        returned ??= unit.variant;
      }
    }
    final imei2 = read.imeis.length == 2 ? read.imeis.last : null;
    // Незнакомый штрихкод — другая модель: прежнюю не подставляем.
    final model =
        boxModel ?? returned ?? (match is UnknownCode ? null : state.model);
    if (model == null) {
      state = state.copyWith(
        prompt: PickModelPrompt(read.imeis.first, imei2: imei2, barcode: code),
      );
      return ScanFeedback.attention;
    }
    return _addImei(read.imeis.first, model, imei2: imei2);
  }

  /// Код, введённый руками, или товар без IMEI.
  Future<ScanFeedback> onCode(String code) async {
    final match = await ref.read(stockRepositoryProvider).lookup(code);
    if (!ref.mounted) return ScanFeedback.error;
    switch (match) {
      case VariantMatch(:final variant) when variant.isSerial:
        // Штрихкод коробки телефона: запоминаем модель, дальше IMEI.
        state = state.copyWith(model: variant, clearPrompt: true);
        return ScanFeedback.attention;
      case VariantMatch(:final variant):
        // Штучный товар: каждый скан — ещё одна штука, без вопросов.
        _addQty(variant, 1);
        return ScanFeedback.added;
      case UnitMatch() || NewImei():
        final imei = Imei.parse(code).valueOrNull;
        if (imei == null) return ScanFeedback.error;
        return await onRead(ScanRead(imeis: [imei])) ?? ScanFeedback.added;
      case UnknownCode(:final code):
        if (RegExp(r'^\d{15}$').hasMatch(code)) {
          state = state.copyWith(
            prompt: const ErrorPrompt(ReceiptError.badImei),
          );
          return ScanFeedback.error;
        }
        state = state.copyWith(prompt: UnknownPrompt(code));
        return ScanFeedback.attention;
    }
  }

  /// Штрихкод прочитался после IMEI и назвал другую модель.
  void _changeModel(Imei imei, StockVariant model) {
    final index = state.lines.indexWhere((l) => l.imei1 == imei);
    if (index < 0) return;
    final line = state.lines[index];
    if (line.variant.variantId == model.variantId) return;
    state = state.copyWith(
      model: model,
      lines: [...state.lines]
        ..[index] = ReceiptLine(
          variant: model,
          imei1: line.imei1,
          imei2: line.imei2,
        ),
    );
  }

  /// Второй IMEI коробки, которую только что приняли по первому.
  Future<void> _attachSecond(Imei first, Imei second) async {
    final match = await ref.read(stockRepositoryProvider).lookup(second.value);
    if (!ref.mounted || match is! NewImei) return;
    final index = state.lines.indexWhere((l) => l.imei1 == first);
    if (index < 0 || state.lines[index].imei2 != null) return;
    final line = state.lines[index];
    state = state.copyWith(
      lines: [...state.lines]
        ..[index] = ReceiptLine(
          variant: line.variant,
          imei1: first,
          imei2: second,
          condition: line.condition,
          batteryPct: line.batteryPct,
          unitCost: line.unitCost,
        ),
    );
  }

  /// Строка из формы «Вручную».
  ScanFeedback addLine(ReceiptLine line) {
    if (line.imei1 case final imei?) {
      return _addImei(imei, line.variant, source: line);
    }
    _addQty(line.variant, line.qty, unitCost: line.unitCost);
    return ScanFeedback.added;
  }

  ScanFeedback _addImei(
    Imei imei,
    StockVariant model, {
    Imei? imei2,
    ReceiptLine? source,
  }) {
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
        source ?? ReceiptLine(variant: model, imei1: imei, imei2: imei2),
      ],
      model: model,
      clearPrompt: true,
      lastAdded: imei.value,
    );
    return ScanFeedback.added;
  }

  /// Все IMEI с фото накладной разом. Те, что уже на складе или в этом
  /// приходе, пропускаем: человек увидит, сколько их было.
  Future<({int added, int skipped})> importPhoto(PhotoCodes photo) async {
    final repo = ref.read(stockRepositoryProvider);
    final model = state.model ?? await variantFromPhoto(repo, photo);
    final fresh = <Imei>[];
    for (final imei in photo.imeis) {
      final onHand = switch (await repo.lookup(imei.value)) {
        UnitMatch(:final unit) => unit.status.isOnHand,
        _ => false,
      };
      final inBatch = state.lines.any(
        (l) => l.imei1 == imei || l.imei2 == imei,
      );
      if (!onHand && !inBatch) fresh.add(imei);
    }
    if (!ref.mounted || fresh.isEmpty) {
      return (added: 0, skipped: photo.imeis.length);
    }
    final skipped = photo.imeis.length - fresh.length;
    if (model == null) {
      state = state.copyWith(
        prompt: PickModelPrompt(fresh.first, more: fresh.sublist(1)),
      );
      return (added: 0, skipped: skipped);
    }
    for (final imei in fresh) {
      _addImei(imei, model);
    }
    return (added: fresh.length, skipped: skipped);
  }

  void _addQty(StockVariant variant, int qty, {Money? unitCost}) {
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

  void setQty(int index, int qty) => state = state.copyWith(
    lines: [...state.lines]..[index] = state.lines[index].copyWith(qty: qty),
  );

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
  Future<Result<String, StockFailure>> post({
    String? supplier,
    String? invoice,
  }) async {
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
          supplier: supplier,
          invoice: invoice,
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

@riverpod
Future<UnitStory> unitStory(Ref ref, String unitId) =>
    ref.watch(stockRepositoryProvider).unitStory(unitId);

@riverpod
Stream<List<UnitPhoto>> unitPhotos(Ref ref, String unitId) =>
    ref.watch(stockRepositoryProvider).watchUnitPhotos(unitId);
