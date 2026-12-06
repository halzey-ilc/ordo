import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('barcode');

/// Что общая база знает о штрихкоде: то, что напечатано на коробке.
@immutable
final class BarcodeInfo {
  const new({required this.name, this.brand, this.serial});

  final String name;
  final String? brand;

  /// `true` — телефон с IMEI, `false` — штучный товар, `null` — неизвестно.
  final bool? serial;
}

/// Вызов серверной функции; в тестах подменяется.
typedef BarcodeRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// Общая база штрихкодов на сервере. Без связи просто ничего не находит:
/// товар заводится вручную, как раньше.
final class BarcodeLookup {
  const new(this._rpc);

  factory supabase(SupabaseClient client) => BarcodeLookup(
    (function, params) => client.rpc<Object?>(function, params: params),
  );

  final BarcodeRpc _rpc;

  Future<BarcodeInfo?> find(String barcode) async {
    final code = barcode.trim();
    if (!RegExp(r'^\d{8,14}$').hasMatch(code)) return null;
    try {
      final data = await _rpc('barcode_lookup', {'p_barcode': code});
      if (data is! Map) return null;
      final name = data['name'];
      if (name is! String || name.trim().isEmpty) return null;
      return BarcodeInfo(
        name: name,
        brand: data['brand'] as String?,
        serial: switch (data['tracking']) {
          'serial' => true,
          'quantity' => false,
          _ => null,
        },
      );
    } on Exception catch (e) {
      _log.info('barcode_lookup: $code', e);
      return null;
    }
  }
}
