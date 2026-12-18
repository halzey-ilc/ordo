import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/home/home_decisions.dart';
import 'package:ordo/features/home/home_screen.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что случилось, одной строкой.
String alertTitle(AppLocalizations l10n, ShiftAlert alert) =>
    switch (alert.kind) {
      'serial_sold_twice' => l10n.alertSerialSoldTwice,
      'sale_cancelled_after_payment' => l10n.alertSaleCancelled,
      'discount_over_limit' => l10n.alertDiscountOver,
      'price_below_min' => l10n.alertBelowMin,
      'cash_mismatch' => l10n.alertCashMismatch,
      'inventory_shortage' => l10n.alertInventoryShortage,
      _ => l10n.alertOther,
    };

/// Подробности из данных сервера: суммы и количество.
String? alertDetails(AppLocalizations l10n, ShiftAlert alert) {
  Money som(int minor) => Money(minor, Currency.kgs);
  return switch (alert.kind) {
    'cash_mismatch' => switch ((
      alert.intOf('expected'),
      alert.intOf('counted'),
    )) {
      (final e?, final c?) => [
        l10n.alertCashDetails(som(e).format(), som(c).format()),
        ?_closeReason(l10n, alert.payload['reason']),
        if (alert.payload['note'] case final String note) '«$note»',
      ].join(' · '),
      _ => null,
    },
    'price_below_min' => switch ((
      alert.intOf('total_minor'),
      alert.intOf('min_total_minor'),
    )) {
      (final t?, final m?) => l10n.alertBelowMinDetails(
        som(t).format(),
        som(m).format(),
      ),
      _ => null,
    },
    'sale_cancelled_after_payment' => switch (alert.intOf('total_minor')) {
      final t? => l10n.alertSumDetails(som(t).format()),
      null => null,
    },
    'inventory_shortage' => switch ((
      alert.intOf('amount'),
      alert.intOf('qty'),
    )) {
      (final a?, final q?) => l10n.alertShortageDetails(som(a).format(), q),
      _ => null,
    },
    _ => null,
  };
}

/// Все нерешённые тревоги: те же строки, что на главной, и то же решение
/// по касанию — позвонить, штраф или «Всё в порядке».
class AlertsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final alerts = ref.watch(shiftAlertsProvider).value ?? const [];
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(backgroundColor: OrdoColors.background),
      body: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.screen,
              0,
              OrdoSpacing.screen,
              OrdoSpacing.lg,
            ),
            child: Text(l10n.alertsTitle, style: OrdoTypography.largeTitle),
          ),
          if (alerts.isEmpty)
            OrdoEmptyState(
              icon: OrdoIcons.checkCircle,
              title: l10n.homeControlEmpty,
            )
          else
            OrdoGroup(children: [for (final a in alerts) AlertRow(alert: a)]),
        ],
      ),
    );
  }
}

/// Причина расхождения, которую назвал продавец при закрытии смены.
String? _closeReason(AppLocalizations l10n, Object? code) =>
    switch (CloseReason.values.where((r) => r.code == code).firstOrNull) {
      final r? => closeReasonLabel(l10n, r),
      null => null,
    };
