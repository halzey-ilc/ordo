import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_briefing.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/presentation/assistant_mode.dart';
import 'package:ordo/features/assistant/presentation/assistant_order_sheet.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/features/assistant/presentation/assistant_steps.dart';
import 'package:ordo/features/assistant/presentation/assistant_turbo_cards.dart';
import 'package:ordo/features/assistant/presentation/assistant_view_model.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Знакомство один раз: что умеет помощник и в каком режиме думать.
class AssistantIntro extends StatefulWidget {
  const new({
    required this.turbo,
    required this.onMode,
    required this.onStart,
    super.key,
  });

  final bool turbo;
  final ValueChanged<bool> onMode;
  final VoidCallback onStart;

  @override
  State<AssistantIntro> createState() => _AssistantIntroState();
}

class _AssistantIntroState extends State<AssistantIntro> {
  bool _mode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(OrdoSpacing.xl),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: _mode
                  ? AssistantModeChoice(
                      turbo: widget.turbo,
                      onChanged: widget.onMode,
                    )
                  : const _Hello(),
            ),
          ),
          OrdoButton(
            label: _mode ? l10n.aiStart : l10n.aiNext,
            onPressed: _mode
                ? widget.onStart
                : () => setState(() => _mode = true),
          ),
        ],
      ),
    );
  }
}

class _Hello extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.aiIntroTitle,
          textAlign: TextAlign.center,
          style: OrdoTypography.largeTitle.copyWith(
            color: OrdoColors.onGraphite,
            fontSize: 29,
          ),
        ),
        const SizedBox(height: OrdoSpacing.md),
        Text(
          l10n.aiIntroText,
          textAlign: TextAlign.center,
          style: OrdoTypography.body.copyWith(
            color: AssistantSkin.of(context).muted,
          ),
        ),
        const SizedBox(height: OrdoSpacing.lg),
        Text(
          l10n.aiIntroNote,
          textAlign: TextAlign.center,
          style: OrdoTypography.footnote.copyWith(
            color: AssistantSkin.of(context).glow,
          ),
        ),
      ],
    );
  }
}

/// Главный экран: помощник начинает сам — касса, заказ, снятая бронь.
class AssistantHome extends ConsumerWidget {
  const new({
    required this.turbo,
    required this.trouble,
    required this.onPrefill,
    required this.onOpen,
    required this.onAsk,
    required this.onSell,
    required this.onHold,
    required this.onPhoto,
    super.key,
  });

  final bool turbo;
  final ValueChanged<String> onPrefill;
  final ValueChanged<AssistantSection> onOpen;
  final SpeechTrouble? trouble;
  final ValueChanged<String> onAsk;
  final VoidCallback onSell;
  final VoidCallback onHold;
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final briefing =
        ref.watch(assistantBriefingProvider).value ?? const AssistantBriefing();
    final expired = ref.watch(expiredHoldsProvider);
    final muted = OrdoTypography.callout.copyWith(
      color: AssistantSkin.of(context).muted,
    );
    final order = briefing.orders.firstOrNull;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
      children: [
        Semantics(
          header: true,
          child: Text(
            _greeting(l10n, briefing),
            textAlign: TextAlign.center,
            style: OrdoTypography.largeTitle.copyWith(
              color: OrdoColors.onGraphite,
              fontSize: 28,
            ),
          ),
        ),
        for (final cart in expired)
          Padding(
            padding: const EdgeInsets.only(top: OrdoSpacing.sm),
            child: Text(
              l10n.aiBriefReleased(
                cart.customer?.name ?? l10n.reportsNoName,
                cart.lines.first.variant.title,
              ),
              textAlign: TextAlign.center,
              style: muted.copyWith(color: OrdoColors.accentTop),
            ),
          ),
        if (trouble case final trouble?)
          Padding(
            padding: const EdgeInsets.only(top: OrdoSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                switch (trouble) {
                  SpeechTrouble.denied => l10n.aiMicDenied,
                  SpeechTrouble.silent => l10n.aiMicSilent,
                },
                textAlign: TextAlign.center,
                style: muted.copyWith(color: OrdoColors.accentTop),
              ),
            ),
          )
        else if (order != null)
          Pressable(
            onPressed: () =>
                unawaited(showAssistantOrder(context, briefing.orders)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.sm),
              child: Text.rich(
                TextSpan(
                  text: order.daysLeft == 0
                      ? l10n.aiBriefOrderToday(order.name, order.qty)
                      : l10n.aiBriefOrder(
                          order.name,
                          order.daysLeft,
                          order.qty,
                        ),
                  children: [
                    const TextSpan(text: ' '),
                    TextSpan(
                      text: l10n.aiBriefOpen,
                      style: TextStyle(color: AssistantSkin.of(context).glow),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: muted,
              ),
            ),
          ),
        const SizedBox(height: OrdoSpacing.lg),
        if (turbo) ...[
          AssistantTurboGrid(
            items: [
              (
                icon: OrdoIcons.factCheckOutlined,
                title: l10n.aiTileCheckup,
                onTap: () => onAsk(l10n.aiAskCheckup),
              ),
              (
                icon: OrdoIcons.percent,
                title: l10n.aiTileStale,
                onTap: () => onAsk(l10n.aiAskStale),
              ),
              (
                icon: OrdoIcons.localOfferOutlined,
                title: l10n.aiTilePrice,
                onTap: () => onPrefill(l10n.aiPricePrefix),
              ),
              (
                icon: OrdoIcons.paymentsOutlined,
                title: l10n.aiTileExpense,
                onTap: () => onPrefill(l10n.aiExpensePrefix),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.md),
            child: Text(
              l10n.aiTurboHint,
              textAlign: TextAlign.center,
              style: OrdoTypography.footnote.copyWith(
                color: AssistantSkin.of(context).muted,
              ),
            ),
          ),
        ],
        _Suggestion(l10n.aiAskHold, onHold),
        _Suggestion(l10n.aiAskSell, onSell),
        _Suggestion(l10n.aiAskReceipt, onPhoto),
        for (final phrase in [
          l10n.aiAskWeek,
          l10n.aiAskDebts,
          if (turbo) l10n.aiAskOrder,
        ])
          _Suggestion(phrase, () => onAsk(phrase)),
      ],
    );
  }

  static String _greeting(AppLocalizations l10n, AssistantBriefing b) =>
      switch ((b.name, b.cashOk)) {
        (final name?, final ok?) => l10n.aiGreet(
          name,
          ok ? l10n.aiCashOk : l10n.aiCashBad,
        ),
        (null, true) => l10n.aiGreetCash,
        (null, false) => l10n.aiGreetCashBad,
        (final name?, null) => l10n.aiGreetName(name),
        _ => l10n.aiHomeText,
      };
}

/// «Слушаю»: слова появляются по мере речи.
class AssistantListening extends StatelessWidget {
  const new({required this.words, super.key});

  final String words;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
      child: Column(
        children: [
          Text(
            l10n.aiListening,
            style: OrdoTypography.largeTitle.copyWith(
              color: OrdoColors.onGraphite,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: OrdoSpacing.xs),
          Text(
            l10n.aiListeningHint,
            textAlign: TextAlign.center,
            style: OrdoTypography.callout.copyWith(
              color: AssistantSkin.of(context).muted,
            ),
          ),
          const SizedBox(height: OrdoSpacing.xl),
          Expanded(
            child: SingleChildScrollView(
              reverse: true,
              child: Text(
                words,
                textAlign: TextAlign.center,
                style: OrdoTypography.title1.copyWith(
                  color: AssistantSkin.of(context).glow,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const new(this.text, this.onTap);

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 54),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: OrdoColors.assistantLine)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: OrdoTypography.callout.copyWith(
                color: OrdoColors.onGraphite,
                fontWeight: OrdoTypography.medium,
              ),
            ),
          ),
          Icon(
            OrdoIcons.chevronRight,
            size: 20,
            color: AssistantSkin.of(context).muted,
          ),
        ],
      ),
    ),
  );
}

class AssistantWorking extends StatelessWidget {
  const new({required this.phrase, required this.steps, super.key});

  final String phrase;
  final List<AssistantStep> steps;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
    child: Align(
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            phrase,
            style: OrdoTypography.title1.copyWith(color: OrdoColors.onGraphite),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          AssistantSteps(steps: steps),
          Text(
            AppLocalizations.of(context).aiWorking,
            style: OrdoTypography.subhead.copyWith(
              color: AssistantSkin.of(context).muted,
            ),
          ),
        ],
      ),
    ),
  );
}
