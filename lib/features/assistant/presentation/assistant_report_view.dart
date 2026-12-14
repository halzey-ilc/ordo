import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/presentation/assistant_cards.dart';
import 'package:ordo/features/assistant/presentation/assistant_order_sheet.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Разбор недели»: вопрос, вывод словами, столбики, что заказать и готовый
/// текст клиентам. Светлый: его читают и правят, а не слушают.
class AssistantReportView extends StatelessWidget {
  const new({
    required this.phrase,
    required this.result,
    required this.composer,
    required this.onAnalytics,
    required this.onBack,
    super.key,
  });

  final String phrase;
  final ReviewResult result;
  final Widget composer;
  final VoidCallback onAnalytics;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = result.days;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: OrdoColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.lg,
                  vertical: OrdoSpacing.xs,
                ),
                child: Row(
                  children: [
                    OrdoCircleButton(
                      icon: OrdoIcons.chevronLeft,
                      semanticLabel: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: onBack,
                    ),
                    const SizedBox(width: OrdoSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              days == 7
                                  ? l10n.aiReportWeek
                                  : l10n.aiReportMonth,
                              style: OrdoTypography.head,
                            ),
                          ),
                          Text(
                            l10n.aiReportPlaces(days),
                            style: OrdoTypography.footnote.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(OrdoSpacing.lg),
                  children: [
                    _Question(phrase),
                    const SizedBox(height: OrdoSpacing.md),
                    _Conclusion(result: result, onAnalytics: onAnalytics),
                    if (result.offer case final offer?) ...[
                      const SizedBox(height: OrdoSpacing.md),
                      ClientTextCard(
                        text: l10n.aiReviewClient(
                          offer.name,
                          offer.price.format(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              composer,
            ],
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 304),
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: OrdoColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(6),
        ),
      ),
      child: Text(
        text,
        style: OrdoTypography.callout.copyWith(color: OrdoColors.onGraphite),
      ),
    ),
  );
}

class _Conclusion extends StatelessWidget {
  const new({required this.result, required this.onAnalytics});

  final ReviewResult result;
  final VoidCallback onAnalytics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ReviewResult(:stats, :best, :orders, :stale, :days) = result;
    final top = stats.daily.isEmpty ? 0 : stats.daily.reduce(math.max);
    final now = DateTime.now();
    final first = orders.firstOrNull;
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [
              if (stats.profit case final profit?)
                l10n.aiReportProfit(profit.format())
              else
                l10n.aiReportRevenue(stats.revenue.format()),
              if (best != null)
                switch (best.percent) {
                  >= 51 => l10n.aiReportLeadHalf(best.name),
                  >= 43 => l10n.aiReportLeadNearHalf(best.name),
                  _ => l10n.aiReportLead(best.percent, best.name),
                },
            ].join(' '),
            style: OrdoTypography.title2,
          ),
          const SizedBox(height: OrdoSpacing.md),
          SizedBox(
            height: 96,
            child: ReportBars(
              stats: stats,
              from: DateTime(now.year, now.month, now.day - days + 1),
              best: top == 0 ? null : stats.daily.indexOf(top),
            ),
          ),
          if (first != null) ...[
            const SizedBox(height: OrdoSpacing.md),
            Text(
              [
                l10n.aiReportOrder(first.qty, first.name, first.daysLeft),
                if (orders.length > 1) l10n.aiReportMore(orders.length - 1),
              ].join(' '),
              style: OrdoTypography.callout,
            ),
          ],
          if (stale.isNotEmpty) ...[
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.aiReportStale(stale.join(', ')),
              style: OrdoTypography.callout,
            ),
          ],
          const SizedBox(height: OrdoSpacing.md),
          Row(
            spacing: OrdoSpacing.sm,
            children: [
              if (orders.isNotEmpty)
                Expanded(
                  child: OrdoButton.small(
                    variant: OrdoButtonVariant.primary,
                    label: l10n.aiReportOpenOrder,
                    onPressed: () =>
                        unawaited(showAssistantOrder(context, orders)),
                  ),
                ),
              Expanded(
                child: OrdoButton.small(
                  label: l10n.aiReviewNumbers,
                  onPressed: onAnalytics,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Готовый текст: правится по «Изменить», уходит только по кнопке.
class ClientTextCard extends StatefulWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  State<ClientTextCard> createState() => _ClientTextCardState();
}

class _ClientTextCardState extends State<ClientTextCard> {
  late final _text = TextEditingController(text: widget.text);
  final _focus = FocusNode();
  bool _telegram = false;
  bool _editing = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _edit() {
    setState(() => _editing = !_editing);
    _editing ? _focus.requestFocus() : _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.aiReviewText, style: OrdoTypography.head),
              ),
              TextButton(
                onPressed: _edit,
                child: Text(
                  _editing ? l10n.aiReportEditDone : l10n.aiReportEdit,
                ),
              ),
            ],
          ),
          OrdoSegmentedControl<bool>(
            segments: const [
              OrdoSegment(value: false, label: 'WhatsApp'),
              OrdoSegment(value: true, label: 'Telegram'),
            ],
            selected: _telegram,
            onChanged: (v) => setState(() => _telegram = v),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          AnimatedContainer(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            decoration: BoxDecoration(
              color: _telegram
                  ? OrdoColors.primaryContainer
                  : OrdoColors.successContainer,
              borderRadius: OrdoRadii.mdAll,
            ),
            child: MessageField(
              controller: _text,
              focus: _focus,
              readOnly: !_editing,
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoButton(
            label: _telegram ? l10n.aiSendTelegram : l10n.aiSendWhatsApp,
            icon: _telegram ? OrdoIcons.telegram : OrdoIcons.whatsapp,
            onPressed: () => unawaited(
              _telegram
                  ? openTelegramText(_text.text)
                  : openWhatsAppText(_text.text),
            ),
          ),
        ],
      ),
    );
  }
}
