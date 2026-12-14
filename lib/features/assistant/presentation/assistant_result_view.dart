import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/presentation/assistant_cards.dart';
import 'package:ordo/features/assistant/presentation/assistant_order_sheet.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/features/assistant/presentation/assistant_steps.dart';
import 'package:ordo/features/assistant/presentation/assistant_turbo_cards.dart';
import 'package:ordo/features/fines/fines.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ответ помощника: короткий итог и одно действие дальше.
class AssistantResultView extends StatelessWidget {
  const new({
    required this.phrase,
    required this.result,
    required this.steps,
    required this.onPick,
    required this.onHold,
    required this.onReceipt,
    required this.onAnalytics,
    required this.onAgain,
    required this.next,
    required this.onNext,
    required this.onAsk,
    required this.onOpen,
    required this.onConfirm,
    required this.onTurbo,
    super.key,
  });

  final String phrase;
  final AssistantResult result;
  final void Function(ShelfItem item, {required bool sell}) onPick;
  final List<AssistantStep> steps;
  final ValueChanged<ShelfItem> onHold;
  final VoidCallback onReceipt;
  final VoidCallback onAnalytics;
  final VoidCallback onAgain;

  /// Следующее дело из той же фразы; `null` — дел больше нет.
  final String? next;
  final VoidCallback onNext;
  final ValueChanged<String> onAsk;
  final ValueChanged<AssistantSection> onOpen;
  final ValueChanged<AssistantChange> onConfirm;
  final VoidCallback onTurbo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = this.result;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.sm),
          child: Text(
            phrase,
            style: OrdoTypography.subhead.copyWith(
              color: AssistantSkin.of(context).muted,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.sm,
            OrdoSpacing.xs,
            OrdoSpacing.sm,
            OrdoSpacing.lg,
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(
              _title(l10n, result),
              style: OrdoTypography.title1.copyWith(
                color: OrdoColors.onGraphite,
              ),
            ),
          ),
        ),
        if (steps.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
              left: OrdoSpacing.sm,
              bottom: OrdoSpacing.md,
            ),
            child: AssistantSteps(steps: steps),
          ),
        ...switch (result) {
          ShelfResult(:final items, :final sell) => [
            _shelf(l10n, items, (item) => onPick(item, sell: sell)),
          ],
          HoldResult(:final items) => [_shelf(l10n, items, onHold)],
          final HeldResult held => [AssistantHeldCard(result: held)],
          CheckupResult(:final checkup) => [
            AssistantCheckupCard(
              checkup: checkup,
              onAsk: onAsk,
              onOpen: onOpen,
            ),
          ],
          ConfirmResult(:final change) => [
            AssistantConfirmCard(
              change: change,
              onConfirm: onConfirm,
              onCancel: next == null ? onAgain : onNext,
            ),
          ],
          TurboOnlyResult() => [
            OrdoButton(label: l10n.aiTurboOn, onPressed: onTurbo),
          ],
          OrderResult(:final lines) when lines.isNotEmpty => [
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                for (final line in lines.take(6))
                  OrdoRow(
                    title: line.name,
                    subtitle: l10n.aiOrderLeft(line.daysLeft),
                    trailing: Text(
                      l10n.reportsQty(line.qty),
                      style: OrdoTypography.head,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(
              label: l10n.aiReportOpenOrder,
              onPressed: () => unawaited(showAssistantOrder(context, lines)),
            ),
          ],
          RevenueResult(:final stats) => [
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                if (stats.profit case final profit?)
                  _Fact(l10n.homeProfit, profit.format()),
                _Fact(l10n.homeChecks, '${stats.checks}'),
                if (stats.averageCheck case final average?)
                  _Fact(l10n.homeAverage, average.format()),
              ],
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(label: l10n.aiDetails, onPressed: onAnalytics),
          ],
          DebtsResult(:final debts) when debts.isNotEmpty => [
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                for (final debt in debts.take(6)) _DebtRow(debt: debt),
              ],
            ),
          ],
          FinesResult(:final fines) when fines.isNotEmpty => [
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                for (final fine in fines.take(6))
                  OrdoRow(
                    title:
                        fine.memberName ?? fineReasonLabel(l10n, fine.reason),
                    subtitle: fine.memberName == null
                        ? fine.note
                        : fineReasonLabel(l10n, fine.reason),
                    trailing: Text(
                      fine.amount.format(),
                      style: OrdoTypography.head,
                    ),
                  ),
              ],
            ),
          ],
          ReceiptResult() => [
            OrdoButton(
              label: l10n.aiOpenCamera,
              icon: OrdoIcons.photoCameraOutlined,
              onPressed: onReceipt,
            ),
          ],
          _ => const [],
        },
        if (_hint(l10n, result) case final hint?)
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.sm),
            child: Text(
              hint,
              style: OrdoTypography.subhead.copyWith(
                color: AssistantSkin.of(context).muted,
              ),
            ),
          ),
        if (next case final next? when result is! ConfirmResult)
          Padding(
            padding: const EdgeInsets.only(top: OrdoSpacing.lg),
            child: OrdoButton(label: l10n.aiNextTask(next), onPressed: onNext),
          ),
        Center(
          child: TextButton(
            onPressed: onAgain,
            style: TextButton.styleFrom(
              foregroundColor: AssistantSkin.of(context).glow,
              minimumSize: const Size(0, OrdoSizes.minTouchTarget),
            ),
            child: Text(l10n.aiAgain),
          ),
        ),
      ],
    );
  }

  static Widget _shelf(
    AppLocalizations l10n,
    List<ShelfItem> items,
    ValueChanged<ShelfItem> onTap,
  ) => OrdoGroup(
    margin: EdgeInsets.zero,
    children: [
      for (final item in items)
        OrdoRow(
          title: item.variant.title,
          subtitle: _left(l10n, item),
          trailing: Text(
            item.variant.salePrice.format(),
            style: OrdoTypography.head,
          ),
          onTap: () => onTap(item),
        ),
    ],
  );

  static String _title(AppLocalizations l10n, AssistantResult result) =>
      switch (result) {
        ShelfResult(:final sell) => sell ? l10n.aiFoundSell : l10n.aiFound,
        RevenueResult(:final stats, :final days) => l10n.aiRevenue(
          l10n.aiPeriod('$days'),
          stats.revenue.format(),
        ),
        ReviewResult(:final stats, :final days) => l10n.aiRevenue(
          l10n.aiPeriod('$days'),
          stats.revenue.format(),
        ),
        OrderResult(:final lines) =>
          lines.isEmpty ? l10n.aiOrderEmpty : l10n.aiOrderFound,
        HoldResult() => l10n.aiHoldPick,
        HeldResult(:final item, customer: final c?) => l10n.aiHeldFor(
          item.variant.title,
          c.name,
        ),
        HeldResult(:final item) => l10n.aiHeld(item.variant.title),
        DebtsResult(:final debts) =>
          debts.isEmpty
              ? l10n.aiNoDebts
              : l10n.aiDebtsTitle(
                  Money.sum(debts.map((d) => d.rest), Currency.kgs).format(),
                ),
        FinesResult(:final fines) =>
          fines.isEmpty
              ? l10n.aiNoFines
              : l10n.aiFinesTitle(Fine.total(fines).format()),
        OpenResult() => l10n.aiWorking,
        CheckupResult(:final checkup) =>
          checkup.allGood ? l10n.aiCheckupGood : l10n.aiCheckupTitle,
        ConfirmResult(change: PriceChange()) => l10n.aiConfirmPrices,
        ConfirmResult() => l10n.aiConfirmTitle,
        ChangedResult() => l10n.aiDone,
        NothingStaleResult() => l10n.aiStaleNone,
        TurboOnlyResult() => l10n.aiTurboOnly,
        NotAllowedResult() => l10n.aiNotAllowed,
        ReceiptResult() => l10n.aiOpenReceipt,
        NotFoundResult(:final query) => l10n.aiNotFound(query),
        UnknownResult() => l10n.aiUnknown,
        NotReadyResult() => l10n.aiNotReady,
      };

  static String? _hint(AppLocalizations l10n, AssistantResult result) =>
      switch (result) {
        ReceiptResult() => l10n.aiOpenReceiptText,
        UnknownResult() => l10n.aiUnknownText,
        ConfirmResult() => l10n.aiConfirmHint,
        TurboOnlyResult() => l10n.aiTurboOnlyText,
        _ => null,
      };

  static String _left(AppLocalizations l10n, ShelfItem item) {
    final imei = item.imei;
    if (imei != null && imei.length > 4) {
      return l10n.aiImei(imei.substring(imei.length - 4));
    }
    return item.qty > 0 ? l10n.reportsQty(item.qty) : l10n.aiNoLeft;
  }
}

class _Fact extends StatelessWidget {
  const new(this.title, this.value);

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => OrdoRow(
    title: title,
    trailing: Text(value, style: OrdoTypography.head),
  );
}

class _DebtRow extends StatelessWidget {
  const new({required this.debt});

  final DebtSummary debt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = debt.customerPhone;
    return OrdoRow(
      title: debt.customerName,
      subtitle: [debt.rest.format(), ?debt.item].join(' · '),
      trailing: phone == null
          ? null
          : OrdoButton.small(
              label: l10n.aiRemind,
              onPressed: () => unawaited(
                openWhatsApp(
                  phone,
                  l10n.debtReminderText(
                    debt.customerName,
                    (debt.nextAmount ?? debt.rest).format(),
                  ),
                ),
              ),
            ),
    );
  }
}
