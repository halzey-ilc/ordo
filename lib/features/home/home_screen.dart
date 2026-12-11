import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/space_sheet.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/home/alerts_screen.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'home_screen.g.dart';

/// Итоги за сегодня (`week == false`) или за 7 дней.
@riverpod
Stream<SalesStats> homeStats(Ref ref, {required bool week}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final days = week ? 7 : 1;
  return ref
      .watch(saleRepositoryProvider)
      .watchStats(
        from: today.subtract(Duration(days: days - 1)),
        days: days,
      );
}

@riverpod
Stream<List<ShiftAlert>> shiftAlerts(Ref ref) =>
    ref.watch(saleRepositoryProvider).watchAlerts();

/// «Сегодня»: не дашборд, а ответ. Первая строка — «Всё сходится» или
/// сколько вещей требуют решения. Деньги в кассе сверяются вживую, тревоги
/// решаются в одно касание прямо в строке.
class HomeScreen extends ConsumerStatefulWidget {
  const new({
    required this.onReceipt,
    required this.onTradeIn,
    required this.onShopMarket,
    required this.onSpace,
    super.key,
  });

  final VoidCallback onReceipt;
  final VoidCallback onTradeIn;

  /// Витрина магазина на Ordo Market.
  final VoidCallback onShopMarket;

  /// Перейти в Ordo Market (`false`) или Ordo Торг (`true`).
  final ValueChanged<bool> onSpace;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _week = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    final stats = ref.watch(homeStatsProvider(week: _week)).value;
    final alerts = ref.watch(shiftAlertsProvider).value ?? const [];
    final now = DateTime.now();
    final date = toBeginningOfSentenceCase(
      DateFormat('EEEE, d MMMM · HH:mm', 'ru').format(now),
    );
    final answer = switch (alerts.length) {
      0 => l10n.homeAllGood,
      1 => l10n.homeAllGoodButOne,
      final n => l10n.homeQuestions(n),
    };

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OrdoSpaceSwitcher(
                        space: OrdoSpace.shop,
                        label: location?.name ?? '',
                        onPressed: () => showSpaceSheet(
                          context,
                          ref,
                          onSpace: widget.onSpace,
                        ),
                      ),
                    ),
                  ),
                  OrdoCircleButton(
                    icon: Icons.chat_bubble_outline,
                    semanticLabel: l10n.chatTitle,
                    badge: switch (ref.watch(chatUnreadProvider)) {
                      0 => null,
                      final n => OrdoCounter(n),
                    },
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatsScreen(backLabel: l10n.navToday),
                      ),
                    ),
                  ),
                  OrdoCircleButton(
                    icon: Icons.notifications_none,
                    semanticLabel: l10n.peopleAlerts,
                    badge: alerts.isEmpty ? null : OrdoCounter(alerts.length),
                    onPressed: () => _openAlerts(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xlg,
                OrdoSpacing.lg,
                OrdoSpacing.xlg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.xxs),
                  Semantics(
                    header: true,
                    child: Text(answer, style: OrdoTypography.title1),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: SyncStatusBar(),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            _Hero(
              stats: stats,
              week: _week,
              onToggle: () => setState(() => _week = !_week),
            ),
            if (alerts.isNotEmpty) ...[
              OrdoSectionHeader('${l10n.homeDecide} · ${alerts.length}'),
              OrdoGroup(
                children: [
                  for (final alert in alerts.take(5))
                    _DecisionRow(alert: alert),
                ],
              ),
            ],
            OrdoSectionHeader(l10n.homeActions),
            OrdoGroup(
              children: [
                OrdoRow(
                  leading: const OrdoIconTile(Icons.qr_code_scanner),
                  title: l10n.homeReceipt,
                  onTap: widget.onReceipt,
                ),
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.swap_horiz,
                    color: OrdoColors.success,
                  ),
                  title: l10n.homeTradeIn,
                  onTap: widget.onTradeIn,
                ),
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.storefront_outlined,
                    color: OrdoColors.accent,
                    iconColor: OrdoColors.graphite,
                  ),
                  title: l10n.homeMarket,
                  subtitle: l10n.homeMarketText,
                  onTap: widget.onShopMarket,
                ),
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.receipt_long_outlined,
                    color: OrdoColors.offline,
                  ),
                  title: l10n.salesHistory,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SalesHistoryScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openAlerts(BuildContext context) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const AlertsScreen()));
}

/// Плита-герой: выручка, прибыль, продажи, средний чек и живая сверка
/// кассы. Касание переключает «сегодня / 7 дней».
class _Hero extends ConsumerWidget {
  const new({required this.stats, required this.week, required this.onToggle});

  final SalesStats? stats;
  final bool week;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = stats;
    final delta = _delta(s);
    final muted = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );
    final shift = ref.watch(currentShiftProvider).value;
    final summary = shift == null
        ? null
        : ref.watch(shiftSummaryProvider(shift)).value;
    final revenue = s?.revenue ?? const Money.zero(Currency.kgs);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      child: Semantics(
        button: true,
        hint: week ? l10n.homeSwitchToday : l10n.homeSwitchWeek,
        child: Pressable(
          onPressed: onToggle,
          child: OrdoSummaryCard(
            title: week ? l10n.homeRevenueWeek : l10n.homeRevenueToday,
            trailing: delta == null
                ? null
                : Text(
                    week
                        ? l10n.homeVsLastWeek(delta)
                        : l10n.homeVsYesterday(delta),
                    style: muted,
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: _number(revenue)),
                      TextSpan(
                        text: ' ${l10n.currencySom}',
                        style: OrdoTypography.title2.copyWith(
                          color: OrdoColors.onPrimaryMuted,
                        ),
                      ),
                    ],
                  ),
                  style: OrdoTypography.display.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.sm),
                Wrap(
                  spacing: OrdoSpacing.xlg,
                  runSpacing: OrdoSpacing.xs,
                  children: [
                    _Figure(
                      label: l10n.homeProfitShort,
                      value: s?.profit == null ? '—' : _number(s!.profit!),
                    ),
                    _Figure(
                      label: l10n.homeChecksShort,
                      value: '${s?.checks ?? 0}',
                    ),
                    _Figure(
                      label: l10n.homeAverageShort,
                      value: s?.averageCheck == null
                          ? '—'
                          : _number(s!.averageCheck!),
                    ),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.only(top: OrdoSpacing.md),
                  padding: const EdgeInsets.only(top: OrdoSpacing.md),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFF1E5F59))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: OrdoColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          shift == null
                              ? Icons.lock_clock_outlined
                              : Icons.check,
                          size: 18,
                          color: OrdoColors.graphite,
                        ),
                      ),
                      const SizedBox(width: OrdoSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shift == null
                                  ? l10n.homeNoShift
                                  : l10n.homeCashOk,
                              style: OrdoTypography.subhead.copyWith(
                                color: OrdoColors.onGraphite,
                              ),
                            ),
                            Text(
                              shift == null
                                  ? l10n.homeNoShiftHint
                                  : [
                                      if (summary != null)
                                        l10n.homeCashExpected(
                                          summary.expectedCash.format(),
                                        ),
                                      l10n.homeShiftOpenSince(
                                        MaterialLocalizations.of(context)
                                            .formatTimeOfDay(
                                              TimeOfDay.fromDateTime(
                                                shift.openedAt.toLocal(),
                                              ),
                                            ),
                                      ),
                                    ].join(' · '),
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Сумма без валюты: «184 350». Валюта стоит отдельно, мельче.
  static String _number(Money money) =>
      money.format().replaceAll(RegExp(r'[^\d\s  .,−-]'), '').trim();

  static String? _delta(SalesStats? s) {
    final before = s?.previousRevenue?.amountMinor ?? 0;
    if (s == null || before == 0) return null;
    final pct = ((s.revenue.amountMinor - before) * 100 / before).round();
    return pct < 0 ? '↓ ${-pct}%' : '↑ $pct%';
  }
}

class _Figure extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: '$label '),
        TextSpan(
          text: value,
          style: const TextStyle(
            color: OrdoColors.onGraphite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
    style: OrdoTypography.subhead.copyWith(color: OrdoColors.onPrimaryMuted),
  );
}

/// Тревога с решением прямо в строке: позвонить тому, кто это сделал,
/// или отметить «Всё в порядке».
class _DecisionRow extends ConsumerWidget {
  const new({required this.alert});

  final ShiftAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(alert.createdAt.toLocal()));
    final location = ref.watch(currentLocationProvider);
    final members = location == null
        ? const <TeamMember>[]
        : ref.watch(teamMembersProvider(location.orgId)).value ?? const [];
    final actorId = [
      'cancelled_by',
      'closed_by',
      'by',
    ].map((k) => alert.payload[k]).whereType<String>().firstOrNull;
    final actor = members.where((m) => m.id == actorId).firstOrNull;
    final phone = actor?.phone;
    final details = alertDetails(l10n, alert);
    return OrdoRow(
      emphasized: true,
      leading: OrdoIconTile(
        alert.isCritical ? Icons.priority_high : Icons.warning_amber_rounded,
        color: alert.isCritical ? OrdoColors.danger : OrdoColors.accent,
        iconColor: alert.isCritical
            ? OrdoColors.onGraphite
            : OrdoColors.graphite,
      ),
      title: alertTitle(l10n, alert),
      subtitle: [time, ?actor?.name, ?details].join(' · '),
      below: Wrap(
        spacing: OrdoSpacing.sm,
        runSpacing: OrdoSpacing.sm,
        children: [
          if (phone != null)
            OrdoButton.small(
              label: l10n.homeCall,
              variant: OrdoButtonVariant.primary,
              onPressed: () =>
                  unawaited(launchUrl(Uri(scheme: 'tel', path: phone))),
            ),
          OrdoButton.small(
            label: l10n.homeOk,
            onPressed: () =>
                ref.read(saleRepositoryProvider).resolveAlert(alert.id),
          ),
        ],
      ),
    );
  }
}
