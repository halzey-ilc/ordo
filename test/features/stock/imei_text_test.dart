import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/stock/domain/imei.dart';

const _a = '352099001761481';
const _b = '356938035643809';

List<String> _find(String text) => [
  for (final i in Imei.findAll(text)) i.value,
];

void main() {
  test('наклейка коробки: два IMEI с подписями', () {
    expect(_find('Model: SM-A556E\nIMEI1: $_a\nIMEI2: $_b\nS/N R58W123'), [
      _a,
      _b,
    ]);
  });

  test('IMEI разбит пробелами, как печатают на коробке', () {
    expect(_find('IMEI 35 209900 176148 1'), [_a]);
    expect(_find('IMEI: 352099-001761-481'), [_a]);
  });

  test('подпись с номером SIM не прилипает к цифрам', () {
    expect(_find('IMEI1 35 209900 176148 1'), [_a]);
    expect(_find('IMEI 2: 35 693803 564380 9'), [_b]);
    expect(_find('IMEI (1) $_a'), [_a]);
  });

  test('буквы вместо цифр после распознавания', () {
    expect(_find('IMEI: 352O99OO176l481'), [_a]);
    expect(_find('IMEI1 3S2099001761481'), [_a]);
  });

  test('два IMEI в одной строке', () {
    expect(_find('$_a $_b'), [_a, _b]);
    expect(_find('IMEI/MEID $_a/$_b'), [_a, _b]);
  });

  test('без ложных: неверная контрольная цифра, EAN, серийный номер', () {
    expect(_find('352099001761482'), isEmpty);
    expect(_find('EAN 4600000000017\nS/N R58W12345ABC'), isEmpty);
    expect(_find('IMEISV 3520990017614801'), isEmpty);
  });

  test('повтор одного IMEI в тексте — одна строка', () {
    expect(_find('IMEI $_a\n||||| $_a'), [_a]);
  });

  test('живая камера: номер засчитан со второго кадра, ошибка — нет', () {
    final a = Imei.parse(_a).valueOrNull!;
    final b = Imei.parse(_b).valueOrNull!;
    // Ошибочное прочтение с верной контрольной цифрой — в одном кадре.
    final glitch = Imei.parse('490154203237518').valueOrNull!;
    final s = ImeiStabilizer();
    expect(s.add([a, glitch]), isFalse);
    expect(s.add([a, b]), isTrue);
    expect(s.add([a, b]), isTrue);
    expect(s.add([a, b]), isFalse);
    expect(s.confirmed, [a, b]);
  });
}
