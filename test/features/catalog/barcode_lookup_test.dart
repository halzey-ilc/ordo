import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/catalog/data/barcode_lookup.dart';

void main() {
  test('находит название, бренд и учёт', () async {
    String? asked;
    final lookup = BarcodeLookup((function, params) async {
      asked = params['p_barcode'] as String?;
      return {'name': 'Galaxy A55', 'brand': 'Samsung', 'tracking': 'serial'};
    });
    final info = await lookup.find(' 8806095426280 ');
    expect(asked, '8806095426280');
    expect(info?.name, 'Galaxy A55');
    expect(info?.brand, 'Samsung');
    expect(info?.serial, isTrue);
  });

  test('не код, нет в базе, нет связи — null', () async {
    var calls = 0;
    final empty = BarcodeLookup((_, _) async {
      calls++;
      return null;
    });
    expect(await empty.find('abc'), isNull);
    expect(calls, 0);
    expect(await empty.find('4600000000017'), isNull);
    final offline = BarcodeLookup((_, _) async => throw Exception('offline'));
    expect(await offline.find('4600000000017'), isNull);
  });
}
