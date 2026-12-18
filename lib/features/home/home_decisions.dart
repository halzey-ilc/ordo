import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/fines/fines.dart';
import 'package:ordo/features/home/alerts_screen.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// «Требует решения»: нарушения смены и просроченные долги. Касание строки
/// открывает решение: позвонить, штраф или «Всё в порядке».
class HomeDecisions extends StatelessWidget {
  const new({
    required this.alerts,
    required this.overdue,
    required this.onDebts,
    this.haggles = const [],
    this.onTorg,
    super.key,
  });

  final List<ShiftAlert> alerts;
  final List<DebtSummary> overdue;
  final VoidCallback onDebts;

  /// Покупатели, которые торгуются и ждут ответа.
  final List<ShopRequest> haggles;
  final VoidCallback? onTorg;

  /// На главной только свежие; остальные — в списке тревог.
  static const _visible = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (alerts.isEmpty && overdue.isEmpty && haggles.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrdoSectionHeader(l10n.homeDecide),
        OrdoGroup(
          children: [
            // Первой: покупатель ждёт минуты, остальное терпит до вечера.
            if (haggles.firstOrNull case final first?)
              OrdoRow(
                leading: const OrdoIconTile(
                  OrdoIcons.showChart,
                  color: OrdoColors.torgBackground,
                  iconColor: OrdoColors.torgSignal,
                ),
                title: l10n.homeHaggles(haggles.length),
                subtitle: [
                  first.title,
                  if (first.buyerPrice ?? first.target case final p?)
                    l10n.haggleCardAsks(p.format()),
                ].join(' · '),
                onTap: onTorg,
              ),
            for (final alert in alerts.take(_visible)) AlertRow(alert: alert),
            if (alerts.length > _visible)
              OrdoRow(
                leading: const OrdoIconTile(
                  OrdoIcons.moreHoriz,
                  color: OrdoColors.offline,
                ),
                title: l10n.homeQuestions(alerts.length),
                onTap: () => Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute<void>(builder: (_) => const AlertsScreen()),
                ),
              ),
            if (overdue.isNotEmpty)
              OrdoRow(
                leading: const OrdoIconTile(OrdoIcons.schedule),
                title: l10n.homeOverdue,
                subtitle: l10n.homeOverdueHint(
                  l10n.debtsClients(
                    overdue.map((d) => d.customerName).toSet().length,
                  ),
                  Money.sum(overdue.map((d) => d.rest), Currency.kgs).format(),
                ),
                onTap: onDebts,
              ),
          ],
        ),
      ],
    );
  }
}

/// Кто это сделал: имя и телефон из команды.
TeamMember? _actor(WidgetRef ref, ShiftAlert alert) {
  final location = ref.watch(currentLocationProvider);
  final members = location == null
      ? const <TeamMember>[]
      : ref.watch(teamMembersProvider(location.orgId)).value ?? const [];
  final id = [
    'cancelled_by',
    'closed_by',
    'by',
  ].map((k) => alert.payload[k]).whereType<String>().firstOrNull;
  return members.where((m) => id != null && m.userId == id).firstOrNull;
}

String _subtitle(BuildContext context, ShiftAlert alert, TeamMember? actor) {
  final local = MaterialLocalizations.of(context);
  final at = alert.createdAt.toLocal();
  final now = DateTime.now();
  final time = local.formatTimeOfDay(TimeOfDay.fromDateTime(at));
  // Сегодняшней хватит времени; у старой важен день.
  final today =
      at.year == now.year && at.month == now.month && at.day == now.day;
  return [
    ?actor?.name,
    ?alertDetails(AppLocalizations.of(context), alert),
    if (today) time else '${local.formatShortMonthDay(at)}, $time',
  ].join(' · ');
}

/// Тревога строкой: значок по виду, кто и когда. Касание открывает решение.
class AlertRow extends ConsumerWidget {
  const new({required this.alert, super.key});

  final ShiftAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrdoRow(
    leading: OrdoIconTile(
      switch (alert.kind) {
        'sale_cancelled_after_payment' => OrdoIcons.close,
        'discount_over_limit' || 'price_below_min' => OrdoIcons.percent,
        'inventory_shortage' => OrdoIcons.inventory2Outlined,
        'cash_mismatch' => OrdoIcons.accountBalanceWalletOutlined,
        _ => OrdoIcons.priorityHigh,
      },
      color: alert.isCritical ? OrdoColors.danger : OrdoColors.accent,
      iconColor: alert.isCritical ? OrdoColors.onGraphite : OrdoColors.graphite,
    ),
    title: alertTitle(AppLocalizations.of(context), alert),
    subtitle: _subtitle(context, alert, _actor(ref, alert)),
    onTap: () => showOrdoSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => _DecisionSheet(alert: alert),
    ),
  );
}

/// Решение по тревоге.
class _DecisionSheet extends ConsumerWidget {
  const new({required this.alert});

  final ShiftAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actor = _actor(ref, alert);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xlg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(alertTitle(l10n, alert), style: OrdoTypography.title1),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              _subtitle(context, alert, actor),
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.xlg),
            if (actor?.phone case final phone?) ...[
              OrdoButton(
                label: l10n.homeCall,
                variant: OrdoButtonVariant.primary,
                onPressed: () =>
                    unawaited(launchUrl(Uri(scheme: 'tel', path: phone))),
              ),
              const SizedBox(height: OrdoSpacing.sm),
            ],
            Row(
              spacing: OrdoSpacing.sm,
              children: [
                Expanded(
                  child: OrdoButton(
                    label: l10n.auditFine,
                    variant: OrdoButtonVariant.danger,
                    onPressed: () => showFineSheet(
                      context,
                      ref,
                      alertId: alert.id,
                      alertKind: alert.kind,
                    ),
                  ),
                ),
                Expanded(
                  child: OrdoButton.secondary(
                    label: l10n.homeOk,
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      await ref
                          .read(saleRepositoryProvider)
                          .resolveAlert(alert.id);
                      navigator.pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
