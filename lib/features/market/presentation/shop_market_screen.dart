import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/haggle_screen.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/shop_agent_rules.dart';
import 'package:ordo/features/market/presentation/shop_hours_sheet.dart';
import 'package:ordo/features/market/presentation/shop_orders_screen.dart';
import 'package:ordo/features/market/presentation/shop_phone_sheet.dart';
import 'package:ordo/features/market/presentation/shop_requests.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Магазин в Market (F-10): витрина, запросы Торга с ценой агента и
/// правила, по которым агент торгуется сам.
class ShopMarketScreen extends ConsumerWidget {
  const new({required this.onOpenMarket, super.key});

  /// Посмотреть витрину глазами покупателя.
  final VoidCallback onOpenMarket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.shopMarketTitle, style: OrdoTypography.title),
      ),
      body: location == null
          ? const SizedBox.shrink()
          : _Body(orgId: location.orgId, onOpenMarket: onOpenMarket),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const new({required this.orgId, required this.onOpenMarket});

  final String orgId;
  final VoidCallback onOpenMarket;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  /// Сохраняемые настройки: экран меняется сразу, сервер догоняет.
  MarketSettings? _draft;

  Future<void> _save(MarketSettings settings) async {
    setState(() => _draft = settings);
    final result = await ref
        .read(marketRepositoryProvider)
        .saveSettings(widget.orgId, settings);
    if (!mounted) return;
    if (result case Err(:final failure)) {
      showMarketError(context, failure);
      setState(() => _draft = null);
    }
    ref.invalidate(marketSettingsProvider(widget.orgId));
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(shopRequestsProvider(widget.orgId))
      ..invalidate(marketSettingsProvider(widget.orgId));
    await ref.read(shopRequestsProvider(widget.orgId).future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final org = widget.orgId;
    final settings = ref.watch(marketSettingsProvider(org));
    final requests = ref.watch(shopRequestsProvider(org));
    if (settings case AsyncError(:final error)) {
      return MarketErrorView(
        error: error,
        onRetry: () => ref.invalidate(marketSettingsProvider(org)),
      );
    }
    final s = _draft ?? settings.value;
    if (s == null) return const Center(child: CircularProgressIndicator());
    final list = requests.value ?? const <ShopRequest>[];
    final open = list.where((r) => r.open && !r.won).length;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xxl),
        children: [
          _Showcase(
            settings: s,
            onToggle: (v) => _save(s.copyWith(showcaseEnabled: v)),
            onOpenMarket: widget.onOpenMarket,
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoGroup(
            children: [
              OrdoRow(
                title: l10n.shopMarketOrdersRow,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ShopOrdersScreen(orgId: org),
                  ),
                ),
              ),
              OrdoRow(
                title: l10n.shopHours,
                subtitle: switch (ref.watch(shopHoursProvider).value?[org]) {
                  final h? => l10n.shopHoursValue(h.opens, h.closes),
                  null => l10n.shopHoursHint,
                },
                onTap: () => unawaited(showShopHoursSheet(context, org)),
              ),
              OrdoRow(
                title: l10n.shopMarketPhone,
                subtitle:
                    ref.watch(shopContactProvider(org)).value?.phone ??
                    (s.showcaseEnabled
                        ? l10n.shopMarketPhoneHint
                        : l10n.shopMarketPhoneOff),
                onTap: s.showcaseEnabled
                    ? () => unawaited(showShopPhoneSheet(context, org))
                    : null,
              ),
            ],
          ),
          OrdoSectionHeader(l10n.shopMarketRequests(open)),
          switch (requests) {
            AsyncError(:final error) => MarketErrorView(
              error: error,
              onRetry: () => ref.invalidate(shopRequestsProvider(org)),
            ),
            AsyncData() when list.isEmpty => Padding(
              padding: const EdgeInsets.all(OrdoSpacing.lg),
              child: Text(
                l10n.shopMarketNoRequests,
                textAlign: TextAlign.center,
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
            ),
            AsyncData() => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.screen,
              ),
              child: Column(
                children: [
                  for (final r in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                      child: ShopRequestCard(
                        request: r,
                        orgId: org,
                        onHaggle: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HaggleScreen(requestId: r.id),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(OrdoSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
          OrdoSectionHeader(l10n.shopMarketRules),
          AgentRulesGroup(settings: s, onSave: _save),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.screen,
              OrdoSpacing.md,
              OrdoSpacing.screen,
              0,
            ),
            child: OrdoButton(
              label: l10n.shopMarketTry,
              variant: OrdoButtonVariant.tonal,
              onPressed: () => showAgentTrial(context, org),
            ),
          ),
        ],
      ),
    );
  }
}

/// Бирюзовая плита: видна ли витрина и сколько на ней товаров.
class _Showcase extends StatelessWidget {
  const new({
    required this.settings,
    required this.onToggle,
    required this.onOpenMarket,
  });

  final MarketSettings settings;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpenMarket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = settings;
    final dim = OrdoTypography.caption.copyWith(color: OrdoColors.mutedOnDark);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.graphite,
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.showcaseEnabled
                      ? l10n.shopMarketShowcaseOn
                      : l10n.shopMarketShowcaseOff,
                  style: OrdoTypography.head.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
              ),
              Switch(
                value: s.showcaseEnabled,
                activeThumbColor: OrdoColors.accent,
                onChanged: onToggle,
              ),
            ],
          ),
          Text(
            l10n.shopMarketItems(s.showcaseItems, s.ordersToday),
            style: dim,
          ),
          const SizedBox(height: OrdoSpacing.xs),
          Text(l10n.shopMarketAutoHint, style: dim),
          const SizedBox(height: OrdoSpacing.md),
          OrdoButton.small(
            label: l10n.shopMarketHowSeen,
            onPressed: onOpenMarket,
          ),
        ],
      ),
    );
  }
}
