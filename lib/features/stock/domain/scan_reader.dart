import 'package:meta/meta.dart';
import 'package:ordo/features/stock/domain/imei.dart';

/// Похоже ли на настоящий код. Камера иногда «видит» код в узоре или
/// на экране ноутбука и отдаёт мусор вроде `!`: такое не показываем.
bool isPlausibleCode(String code) =>
    code.length >= 4 &&
    RegExp('[0-9A-Za-z]').hasMatch(code) &&
    !RegExp(r'[\x00-\x1F\x7F]').hasMatch(code);

/// Штрихкод товара (EAN/UPC/GTIN) с верной контрольной цифрой.
bool isProductBarcode(String code) {
  if (!RegExp(r'^(\d{8}|\d{12,14})$').hasMatch(code)) return false;
  var sum = 0;
  for (var i = 0; i < code.length; i++) {
    final digit = code.codeUnitAt(code.length - 1 - i) - 0x30;
    sum += i.isOdd ? digit * 3 : digit;
  }
  return sum % 10 == 0;
}

/// Что камера прочитала с одной коробки.
@immutable
final class ScanRead {
  const new({this.imeis = const [], this.barcode, this.other, this.companion});

  /// IMEI коробки. Два — телефон с двумя SIM, больше — в кадре несколько
  /// коробок.
  final List<Imei> imeis;

  /// Штрихкод модели или товара.
  final String? barcode;

  /// Свой код магазина или серийный номер: только если больше ничего нет.
  final String? other;

  /// IMEI, который уже отдан и всё ещё в кадре: эти коды с той же коробки.
  final Imei? companion;

  bool get hasManyPhones => imeis.length > 2;

  /// Самый точный код: телефон, потом товар, потом всё остальное.
  String get best => imeis.firstOrNull?.value ?? barcode ?? other ?? '';
}

/// Собирает коды коробки из кадров камеры.
///
/// На коробке телефона рядом штрихкод модели, серийный номер и один-два
/// IMEI, а камера видит их не разом. Поэтому короткое время копим, потом
/// отдаём всё вместе. Отданный код молчит, пока он в кадре: продавцу нужен
/// один скан, а не десять.
final class ScanReader {
  /// IMEI уже есть: ждём второй и штрихкод.
  static const _withImei = Duration(milliseconds: 350);

  /// Виден только штрихкод или серийный номер: IMEI прочитается чуть позже.
  static const settle = Duration(milliseconds: 700);

  /// Цифры читаются по строке за раз: второму IMEI нужно больше времени.
  static const _oneByDigits = Duration(milliseconds: 1000);

  /// Через сколько точно пора отдать накопленное.
  static const Duration longest = _oneByDigits;

  /// Номера читаются с цифр, а не со штрихкодов.
  bool digits = false;

  /// Сколько код помнится после того, как коробку убрали.
  static const _forget = Duration(milliseconds: 2500);

  /// Столько кадр считается «тем же самым».
  static const _together = Duration(milliseconds: 600);

  final _pending = <String>{};
  final _given = <String, DateTime>{};
  DateTime? _since;

  /// Коды одного кадра. `null` — отдавать пока нечего.
  ScanRead? add(Iterable<String> codes, DateTime now) {
    _given.removeWhere((_, seen) => now.difference(seen) > _forget);
    for (final raw in codes) {
      for (final code in _split(raw.trim())) {
        if (_given.containsKey(code)) {
          _given[code] = now;
        } else {
          _pending.add(code);
          _since ??= now;
        }
      }
    }
    return flush(now);
  }

  /// Отдаёт накопленное, если подождали достаточно.
  ScanRead? flush(DateTime now) {
    final since = _since;
    if (since == null) return null;
    final imeis = [for (final c in _pending) ?Imei.parse(c).valueOrNull];
    final wait = switch (imeis.length) {
      0 => settle,
      1 when digits => _oneByDigits,
      _ => _withImei,
    };
    if (now.difference(since) < wait) return null;
    final barcode = _pending.where(isProductBarcode).firstOrNull;
    final companion = [
      for (final MapEntry(:key, :value) in _given.entries)
        if (now.difference(value) <= _together) ?Imei.parse(key).valueOrNull,
    ].firstOrNull;
    final known = _given.values.any((t) => now.difference(t) <= _together);
    final other = _pending
        .where((c) => Imei.parse(c).isErr && !isProductBarcode(c))
        .firstOrNull;
    for (final code in _pending) {
      _given[code] = now;
    }
    _pending.clear();
    _since = null;
    if (imeis.isEmpty && barcode == null) {
      // Серийный номер уже принятой коробки: молчим.
      return known || other == null ? null : ScanRead(other: other);
    }
    return ScanRead(imeis: imeis, barcode: barcode, companion: companion);
  }

  /// Пока открыта карточка, камера смотрит, но не собирает.
  void skip() {
    _pending.clear();
    _since = null;
  }

  /// Номер eSIM: на экране *#06# он стоит первым, но телефон не называет.
  static final RegExp _eid = RegExp(r'^89\d{30}$');

  /// «IMEI:35…» и QR со всей наклейкой — это тоже IMEI внутри кода.
  static Iterable<String> _split(String code) {
    if (!isPlausibleCode(code) || _eid.hasMatch(code)) return const [];
    if (isProductBarcode(code)) return [code];
    final imeis = Imei.findAll(code);
    return imeis.isEmpty ? [code] : [for (final i in imeis) i.value];
  }
}
