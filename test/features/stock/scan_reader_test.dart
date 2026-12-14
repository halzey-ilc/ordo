import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/stock/domain/scan_reader.dart';

const _a = '352099001761481';
const _b = '356938035643809';
const _c = '490154203237518';
const _ean = '4006381333931';
const _serial = 'R58W12345ABC';

void main() {
  late ScanReader reader;
  late DateTime now;
  setUp(() {
    reader = ScanReader();
    now = DateTime(2026);
  });

  ScanRead? frame(List<String> codes, {int after = 100}) {
    now = now.add(Duration(milliseconds: after));
    return reader.add(codes, now);
  }

  /// Держим коробку в кадре, пока не отдаст.
  ScanRead? hold(List<String> codes, {int frames = 12}) {
    for (var i = 0; i < frames; i++) {
      if (frame(codes) case final read?) return read;
    }
    return null;
  }

  test('коробка телефона: серийный номер первым не мешает IMEI', () {
    final read = hold([_serial, _ean, _a, _b])!;
    expect([for (final i in read.imeis) i.value], [_a, _b]);
    expect(read.barcode, _ean);
    expect(read.best, _a);
    expect(read.other, isNull);
  });

  test('IMEI прочитался позже штрихкода: отдаются вместе', () {
    expect(frame([_ean]), isNull);
    expect(frame([_ean], after: 300), isNull);
    final read = hold([_ean, _a])!;
    expect(read.barcode, _ean);
    expect(read.best, _a);
  });

  test('код молчит, пока в кадре, и снова работает, когда вернули', () {
    expect(hold([_a]), isNotNull);
    expect(hold([_a], frames: 60), isNull);
    expect(hold([], frames: 30), isNull);
    expect(hold([_a])?.best, _a);
  });

  test('второй IMEI той же коробки знает, чей он', () {
    expect(hold([_a])?.best, _a);
    final late = hold([_a, _b])!;
    expect(late.imeis.single.value, _b);
    expect(late.companion?.value, _a);
  });

  test('цифры: второй IMEI ждём дольше, чем в штрихкодах', () {
    reader.digits = true;
    expect(frame([_a]), isNull);
    expect(frame([_a], after: 600), isNull);
    final read = hold([_b])!;
    expect([for (final i in read.imeis) i.value], [_a, _b]);
  });

  test('номер eSIM с экрана *#06# — не товар', () {
    expect(hold(['89049032006008882600100817813856'], frames: 30), isNull);
  });

  test('следующая коробка — сама по себе', () {
    expect(hold([_a]), isNotNull);
    hold([], frames: 8);
    expect(hold([_b])?.companion, isNull);
  });

  test('серийный номер принятой коробки молчит, чужой код — нет', () {
    expect(hold([_a]), isNotNull);
    expect(hold([_a, _serial]), isNull);
    expect(ScanReader().add([_serial], now), isNull);
    hold([], frames: 30);
    expect(hold(['ORDO-001'])?.other, 'ORDO-001');
  });

  test('несколько телефонов в кадре', () {
    expect(hold([_a, _b, _c])!.hasManyPhones, isTrue);
  });

  test('QR наклейки с текстом — это IMEI', () {
    expect(hold(['IMEI1:$_a;SN:$_serial'])?.best, _a);
  });

  test('пока открыта карточка, коды не копятся', () {
    frame([_a]);
    reader.skip();
    expect(reader.flush(now.add(const Duration(seconds: 2))), isNull);
  });

  test('контрольная цифра штрихкода', () {
    expect(isProductBarcode(_ean), isTrue);
    expect(isProductBarcode('4006381333932'), isFalse);
    expect(isProductBarcode('96385074'), isTrue);
  });
}
