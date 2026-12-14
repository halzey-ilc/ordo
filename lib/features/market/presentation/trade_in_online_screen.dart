import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/torg_live_screen.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Trade-in онлайн: магазины оценивают телефон покупателя.
class TradeInOnlineScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TradeInOnlineScreen> createState() =>
      _TradeInOnlineScreenState();
}

enum _Condition { excellent, good, worn }

class _TradeInOnlineScreenState extends ConsumerState<TradeInOnlineScreen> {
  final _model = TextEditingController();
  _Condition _condition = _Condition.good;
  double _battery = 85;
  bool _busy = false;

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  String _conditionText(AppLocalizations l10n, _Condition c) => switch (c) {
    _Condition.excellent => l10n.tradeInExcellent,
    _Condition.good => l10n.tradeInGood,
    _Condition.worn => l10n.tradeInWorn,
  };

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final model = _model.text.trim();
    final text = [
      model,
      _conditionText(l10n, _condition),
      l10n.cashierBattery(_battery.round()),
    ].join(' · ');
    if (!await requireAccount(context, ref, AccountReason.sell)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .createRequest(
          TorgDraft(text: text, kind: TorgKind.tradeIn, model: model),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        ref.invalidate(myRequestsProvider);
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TorgLiveScreen(
              requestId: value,
              title: text,
              kind: TorgKind.tradeIn,
              tradeInValue: null,
            ),
          ),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            // Экран открывается с главной маркета, а не вкладкой: нужен
            // явный путь назад.
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(OrdoIcons.chevronLeft),
                label: Text(l10n.marketBack),
              ),
            ),
            Text(l10n.tradeInOnlineTitle, style: OrdoTypography.largeTitle),
            Text(
              l10n.tradeInOnlineSubtitle,
              style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoTextField(
              label: l10n.tradeInPickModel,
              hint: 'iPhone 12 64 ГБ',
              controller: _model,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: OrdoSpacing.md),
            Text(l10n.tradeInCondition, style: OrdoTypography.subtitle),
            const SizedBox(height: OrdoSpacing.xs),
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final c in _Condition.values)
                  OrdoChip(
                    label: _conditionText(l10n, c),
                    selected: _condition == c,
                    onSelected: (_) => setState(() => _condition = c),
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tradeInBatteryLabel,
                    style: OrdoTypography.subtitle,
                  ),
                ),
                Text('${_battery.round()}%', style: OrdoTypography.amountSmall),
              ],
            ),
            Slider(
              value: _battery,
              min: 50,
              max: 100,
              divisions: 50,
              activeColor: OrdoColors.graphite,
              onChanged: (v) => setState(() => _battery = v),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton(
              label: l10n.tradeInAskShops,
              onPressed: _busy || _model.text.trim().isEmpty ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
