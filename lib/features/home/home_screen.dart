import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/space_sheet.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/home/home_decisions.dart';
import 'package:ordo/features/home/home_hero.dart';
import 'package:ordo/features/home/home_spaces.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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

/// «Сегодня»: выручка дня, что требует решения и быстрые действия.
/// Аккаунт, точки и управление — за аватаром справа.
class HomeScreen extends ConsumerStatefulWidget {
  const new({
    required this.onTradeIn,
    required this.onShopMarket,
    required this.onSpace,
    required this.onAssistant,
    required this.onAnalytics,
    required this.onPhotoReceipt,
    required this.onPeople,
    required this.onReports,
    required this.onSettings,
    required this.onDebts,
    required this.onTorg,
    super.key,
  });

  final VoidCallback onTradeIn;

  /// Витрина магазина на Ordo Market.
  final VoidCallback onShopMarket;

  /// Перейти в Ordo Market (`false`) или Ordo Торг (`true`).
  final ValueChanged<bool> onSpace;

  final VoidCallback onAssistant;

  /// Живая аналитика: касание плиты с выручкой.
  final VoidCallback onAnalytics;

  /// Приход по фото коробки.
  final VoidCallback onPhotoReceipt;

  /// Смена, команда и настройки.
  final VoidCallback onPeople;
  final VoidCallback onReports;
  final VoidCallback onSettings;

  /// Долги: касание строки «Просроченные долги».
  final VoidCallback onDebts;

  /// Покупатели ждут ответа в Торге: один — сразу его стол, иначе `null`.
  final ValueChanged<String?> onTorg;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(homeStatsProvider(week: false)).value;
    final alerts = ref.watch(shiftAlertsProvider).value ?? const [];
    final manager = ref.watch(isManagerProvider).value ?? false;
    final haggles = ref.watch(torgDeskProvider.select((d) => d.waiting));
    final now = DateTime.now();
    final overdue = [
      for (final d
          in ref.watch(openDebtsProvider).value ?? const <DebtSummary>[])
        if (d.overdue(now)) d,
    ];

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.tabBarClearance),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.screen,
                OrdoSpacing.lg,
                OrdoSpacing.screen,
                OrdoSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat(
                            'EEEE, d MMMM',
                            'ru',
                          ).format(now).toUpperCase(),
                          style: OrdoTypography.caption.copyWith(
                            color: OrdoColors.muted,
                            fontWeight: OrdoTypography.semibold,
                          ),
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.homeToday,
                            style: OrdoTypography.largeTitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _AssistantPill(onPressed: widget.onAssistant),
                  AccountAvatar(
                    onPressed: () => showSpaceSheet(
                      context,
                      onSpace: widget.onSpace,
                      onPeople: widget.onPeople,
                      onReports: widget.onReports,
                      onShopMarket: widget.onShopMarket,
                      onSettings: widget.onSettings,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: SyncStatusBar(quiet: true),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            HomeHero(
              stats: stats,
              daily: ref.watch(homeStatsProvider(week: true)).value?.daily,
              onTap: widget.onAnalytics,
            ),
            const SizedBox(height: OrdoSpacing.sm),
            // Сразу под выручкой: ниже решений их не находили.
            OrdoQuickActions(
              children: [
                OrdoQuickAction(
                  icon: OrdoIcons.swapHoriz,
                  label: l10n.homeTradeIn,
                  onPressed: widget.onTradeIn,
                ),
                OrdoQuickAction(
                  icon: OrdoIcons.receiptLongOutlined,
                  label: l10n.salesHistory,
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SalesHistoryScreen(),
                        ),
                      ),
                ),
                OrdoQuickAction(
                  icon: OrdoIcons.photoCameraOutlined,
                  label: l10n.homePhotoShort,
                  onPressed: widget.onPhotoReceipt,
                ),
                if (manager)
                  OrdoQuickAction(
                    icon: OrdoIcons.barChartRounded,
                    label: l10n.analyticsTitle,
                    onPressed: widget.onAnalytics,
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.sm),
            HomeSpaces(onSpace: widget.onSpace),
            HomeDecisions(
              alerts: alerts,
              overdue: overdue,
              haggles: haggles,
              onTorg: () =>
                  widget.onTorg(haggles.length == 1 ? haggles.single.id : null),
              onDebts: widget.onDebts,
            ),
          ],
        ),
      ),
    );
  }
}

/// Вход к помощнику: тёмная капсула, заметная, но не главная кнопка.
class _AssistantPill extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      semanticLabel: l10n.aiTitle,
      onPressed: onPressed,
      child: Container(
        height: OrdoSizes.controlSmall,
        margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xs),
        padding: const EdgeInsets.only(
          left: OrdoSpacing.sm - 2,
          right: OrdoSpacing.lg,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [OrdoColors.assistantTop, OrdoColors.assistantBase],
          ),
          borderRadius: OrdoRadii.pillAll,
          border: Border.all(
            color: OrdoColors.assistantMint.withValues(alpha: 0.28),
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              const OrdoAiMark(size: 32),
              const SizedBox(width: OrdoSpacing.sm - 2),
              Text(
                l10n.aiShort,
                style: OrdoTypography.label.copyWith(
                  color: OrdoColors.onGraphite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
