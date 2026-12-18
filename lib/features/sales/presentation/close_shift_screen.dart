import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/sales/presentation/shift_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Подпись причины расхождения.
String closeReasonLabel(AppLocalizations l10n, CloseReason reason) =>
    switch (reason) {
      CloseReason.change => l10n.closeReasonChange,
      CloseReason.expense => l10n.closeReasonExpense,
      CloseReason.receiptError => l10n.closeReasonReceipt,
      CloseReason.unknown => l10n.closeReasonUnknown,
    };

/// Закрытие смены (F-08b): пересчитать наличные, сразу увидеть, сошлось ли,
/// а если нет — одним касанием назвать причину. Без подтверждений.
class CloseShiftScreen extends ConsumerStatefulWidget {
  const new({required this.shift, super.key});

  final Shift shift;

  @override
  ConsumerState<CloseShiftScreen> createState() => _CloseShiftScreenState();
}

class _CloseShiftScreenState extends ConsumerState<CloseShiftScreen> {
  final _counted = TextEditingController();
  final _note = TextEditingController();
  CloseReason? _reason;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _counted.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _counted.dispose();
    _note.dispose();
    super.dispose();
  }

  Money? get _countedMoney =>
      _counted.text.trim().isEmpty ? null : parseSom(_counted.text);

  Future<void> _close(Money counted) async {
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(shiftRepositoryProvider)
        .closeShift(widget.shift, counted, reason: _reason, note: _note.text);
    if (!mounted) return;
    switch (result) {
      case Ok(value: final expected):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              counted == expected ? l10n.closeDone : l10n.closeDoneMismatch,
            ),
          ),
        );
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() => _busy = false);
        messenger.showSnackBar(
          SnackBar(content: Text(shiftFailureText(l10n, failure))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(shiftSummaryProvider(widget.shift)).value;
    final expected = summary?.expectedCash;
    final counted = _countedMoney;
    final diff = counted == null || expected == null
        ? null
        : counted - expected;
    final mismatch = diff != null && !diff.isZero;
    final ready =
        counted != null && expected != null && (!mismatch || _reason != null);
    final onDark = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );

    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(title: Text(l10n.shiftCloseTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
            padding: const EdgeInsets.all(OrdoSpacing.xlg),
            decoration: const BoxDecoration(
              gradient: OrdoGradients.primary,
              borderRadius: OrdoRadii.xlAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.shiftExpected, style: onDark),
                Text(
                  expected?.format() ?? '—',
                  style: OrdoTypography.display.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
                if (summary != null) _Breakdown(summary),
              ],
            ),
          ),
          OrdoSectionHeader(l10n.closeCountLabel),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
            child: TextField(
              key: const ValueKey('counted'),
              controller: _counted,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: OrdoTypography.amountMedium,
              decoration: InputDecoration(
                hintText: '0',
                suffixText: l10n.currencySom,
              ),
            ),
          ),
          if (diff != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.md,
                OrdoSpacing.lg,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: diff.isZero
                    ? OrdoBadge(l10n.homeCashOk, tone: OrdoBadgeTone.success)
                    : diff.isNegative
                    ? OrdoBadge(
                        l10n.closeShort((-diff).format()),
                        tone: OrdoBadgeTone.danger,
                      )
                    : OrdoBadge(
                        l10n.closeOver(diff.format()),
                        tone: OrdoBadgeTone.warning,
                      ),
              ),
            ),
          if (mismatch) ...[
            OrdoSectionHeader(l10n.closeReasonTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: Wrap(
                spacing: OrdoSpacing.sm,
                runSpacing: OrdoSpacing.sm,
                children: [
                  for (final reason in CloseReason.values)
                    OrdoChip(
                      label: closeReasonLabel(l10n, reason),
                      selected: _reason == reason,
                      onSelected: (_) => setState(() => _reason = reason),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.md,
                OrdoSpacing.lg,
                0,
              ),
              child: TextField(
                controller: _note,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.closeNoteHint),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xlg),
              child: Text(
                l10n.shiftOwnerNotified,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
            ),
          ],
          if (summary != null && summary.byMethod.isNotEmpty) ...[
            OrdoSectionHeader(l10n.closeByMethod),
            OrdoGroup(
              children: [
                for (final MapEntry(:key, :value) in summary.byMethod.entries)
                  OrdoRow(
                    title: shiftMethodLabel(l10n, key),
                    trailing: Text(value.format(), style: OrdoTypography.head),
                  ),
              ],
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.lg),
            child: OrdoButton(
              label: l10n.shiftClose,
              loading: _busy,
              onPressed: ready && !_busy ? () => _close(counted) : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Откуда взялась сумма «Должно быть»: продавец видит, что считал не он один,
/// и сразу находит строку, где ошибся. Пустые строки не показываем.
class _Breakdown extends StatelessWidget {
  const new(this.summary);

  final ShiftSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = [
      (l10n.closeFromOpening, summary.openingCash, false),
      (l10n.closeFromSales, summary.cashSales, false),
      (l10n.closeFromDebts, summary.cashDebtPayments, false),
      (l10n.closeFromRefunds, summary.cashRefunds, true),
      (l10n.closeFromExpenses, summary.expenses, true),
    ].where((l) => !l.$2.isZero);
    if (lines.isEmpty) return const SizedBox.shrink();
    final style = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );
    return Padding(
      padding: const EdgeInsets.only(top: OrdoSpacing.md),
      child: Column(
        spacing: OrdoSpacing.xxs,
        children: [
          for (final (label, amount, minus) in lines)
            Row(
              children: [
                Expanded(child: Text(label, style: style)),
                Text(
                  '${minus ? '−' : '+'} ${amount.format()}',
                  style: style.copyWith(
                    color: OrdoColors.onGraphite,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
