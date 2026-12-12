import 'package:meta/meta.dart';
import 'package:ordo/features/stock/domain/stock.dart';

/// Фото именно этого телефона, а не модели.
@immutable
final class UnitPhoto {
  const new({required this.path, required this.isBox});

  /// Путь в закрытом хранилище фото телефонов.
  final String path;

  /// На снимке коробка, и IMEI на ней совпал с телефоном.
  final bool isBox;
}

/// Бронь Маркета, которая ждёт этот телефон или такую же модель.
typedef UnitBooking = ({String code, DateTime at, String? buyer, bool exact});

/// То, что знает только сервер: кто принял и отправил, от какого
/// поставщика пришёл, кто забронировал.
@immutable
final class UnitStory {
  const new({
    this.supplier,
    this.receivedBy,
    this.invoice,
    this.movedBy = const [],
    this.booking,
  });

  factory fromJson(Map<String, Object?> json) {
    final received = json['received'];
    final booking = json['booking'];
    return UnitStory(
      supplier: received is Map ? received['supplier'] as String? : null,
      receivedBy: received is Map ? received['person'] as String? : null,
      invoice: received is Map ? received['note'] as String? : null,
      movedBy: [
        if (json['transfers'] case final List<Object?> people)
          for (final p in people) p as String?,
      ],
      booking: switch (booking) {
        {'code': final String code, 'at': final String at} => (
          code: code,
          at: DateTime.parse(at),
          buyer: booking['buyer'] as String?,
          exact: booking['exact'] == true,
        ),
        _ => null,
      },
    );
  }

  final String? supplier;
  final String? receivedBy;
  final String? invoice;

  /// Кто отправлял, по порядку перемещений.
  final List<String?> movedBy;
  final UnitBooking? booking;

  /// Дополняет историю с телефона. Без сети история остаётся прежней.
  List<UnitEvent> enrich(List<UnitEvent> events) {
    var moves = 0;
    return [
      for (final e in events)
        switch (e.kind) {
          UnitEventKind.received => e.copyWith(
            supplier: supplier,
            person: receivedBy,
            note: invoice,
          ),
          UnitEventKind.transferSent => e.copyWith(
            person: movedBy.elementAtOrNull(moves++),
          ),
          _ => e,
        },
      if (booking case final b?)
        UnitEvent(
          kind: b.exact ? UnitEventKind.booked : UnitEventKind.bookedModel,
          at: b.at,
          person: b.buyer,
          note: b.code,
        ),
    ];
  }
}
