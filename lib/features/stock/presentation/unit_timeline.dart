import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Жизнь телефона»: точки на линии, последняя — акцентом.
class UnitTimeline extends StatelessWidget {
  const new({required this.events, this.boxPhoto = false, super.key});

  final List<UnitEvent> events;

  /// Есть фото коробки: отмечаем в строке прихода.
  final bool boxPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    return Container(
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
            child: Semantics(
              header: true,
              child: Text(
                l10n.unitLife.toUpperCase(),
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.muted,
                  fontWeight: OrdoTypography.semibold,
                ),
              ),
            ),
          ),
          for (final (i, event) in events.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 20,
                    child: Column(
                      children: [
                        const SizedBox(height: 4),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == events.length - 1
                                ? OrdoColors.accent
                                : i == 0
                                ? OrdoColors.primary
                                : OrdoColors.primarySoft,
                          ),
                        ),
                        if (i < events.length - 1)
                          const Expanded(
                            child: VerticalDivider(
                              width: 2,
                              thickness: 2,
                              color: OrdoColors.border,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < events.length - 1 ? OrdoSpacing.lg : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _title(l10n, event),
                                  style: OrdoTypography.head,
                                ),
                              ),
                              if (event.amount case final amount?)
                                Text(
                                  amount.format(),
                                  style: OrdoTypography.head,
                                ),
                            ],
                          ),
                          Text(
                            _details(l10n, event, now),
                            style: OrdoTypography.footnote.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// «2 дек · Айбек · накладная 0148 · фото коробки».
  String _details(AppLocalizations l10n, UnitEvent e, DateTime now) {
    final at = e.at.toLocal();
    final booked =
        e.kind == UnitEventKind.booked || e.kind == UnitEventKind.bookedModel;
    final today = DateUtils.isSameDay(at, now);
    return [
      if (today)
        '${l10n.chatToday.toLowerCase()} ${DateFormat.Hm('ru').format(at)}'
      else
        DateFormat(
          at.year == now.year ? 'd MMM' : 'd MMM yyyy',
          'ru',
        ).format(at),
      // Маршрут перемещения уже в заголовке.
      if (e.kind != UnitEventKind.transferSent) ?e.place,
      ?e.person,
      if (e.note case final note? when booked)
        l10n.unitEventBookingCode(note)
      else if (e.note case final note?)
        l10n.unitEventInvoice(note),
      if (boxPhoto && e.kind == UnitEventKind.received) l10n.unitEventBoxPhoto,
    ].join(' · ');
  }

  static String _title(AppLocalizations l10n, UnitEvent event) =>
      switch (event.kind) {
        UnitEventKind.received => switch (event.supplier) {
          final supplier? => l10n.unitEventReceivedFrom(supplier),
          null => l10n.unitEventReceived,
        },
        UnitEventKind.booked => l10n.unitEventBooked,
        UnitEventKind.bookedModel => l10n.unitEventBookedModel,
        UnitEventKind.tradeIn => l10n.unitEventTradeIn,
        UnitEventKind.transferSent => switch (event.place) {
          final route? => l10n.unitEventMoved(route),
          null => l10n.unitEventTransferSent,
        },
        UnitEventKind.transferReceived => l10n.unitEventTransferReceived,
        UnitEventKind.sold => l10n.unitEventSold,
        UnitEventKind.returned => l10n.unitEventReturned,
      };
}
