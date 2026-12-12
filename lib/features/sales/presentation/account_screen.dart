import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/features/sales/presentation/money_view_model.dart';
import 'package:ordo/features/sales/presentation/shift_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Side { all, income, outcome }

/// Операции одного счёта: что пришло и ушло, по дням.
class AccountScreen extends ConsumerStatefulWidget {
  const new({required this.method, required this.period, super.key});

  final PaymentMethod method;
  final MoneyPeriod period;

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  late MoneyPeriod _period = widget.period;
  _Side _side = _Side.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final flow =
        ref.watch(moneyFlowProvider(_period)).value ?? const MoneyFlow([]);
    final account = MoneyFlow([
      for (final m in flow.moves)
        if (m.method == widget.method) m,
    ]);
    final moves = [
      for (final m in account.moves)
        if (_side == _Side.all || m.isIncome == (_side == _Side.income)) m,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(paymentLabel(l10n, widget.method))),
      body: OrdoLazyList(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xxl),
        header: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: OrdoSegmentedControl(
              segments: moneyPeriodSegments(l10n),
              selected: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          _Total(method: widget.method, flow: account),
          const SizedBox(height: OrdoSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xxl),
            child: Text(
              l10n.moneyAccountNote,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: Wrap(
              spacing: OrdoSpacing.sm,
              children: [
                for (final side in _Side.values)
                  OrdoChip(
                    label: switch (side) {
                      _Side.all => l10n.moneyFlowAll,
                      _Side.income => l10n.moneyFlowIn,
                      _Side.outcome => l10n.moneyFlowOut,
                    },
                    selected: _side == side,
                    onSelected: (_) => setState(() => _side = side),
                  ),
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          if (moves.isEmpty)
            OrdoEmptyState(icon: OrdoIcons.history, title: l10n.moneyNoMoves),
        ],
        itemCount: moves.length,
        itemBuilder: (_, i) => _MoveRow(
          move: moves[i],
          index: i,
          count: moves.length,
          newDay:
              i == 0 ||
              !DateUtils.isSameDay(
                moves[i - 1].at.toLocal(),
                moves[i].at.toLocal(),
              ),
          lastOfDay:
              i == moves.length - 1 ||
              !DateUtils.isSameDay(
                moves[i + 1].at.toLocal(),
                moves[i].at.toLocal(),
              ),
        ),
      ),
    );
  }
}

List<OrdoSegment<MoneyPeriod>> moneyPeriodSegments(AppLocalizations l10n) => [
  OrdoSegment(value: MoneyPeriod.today, label: l10n.moneyToday),
  OrdoSegment(value: MoneyPeriod.week, label: l10n.moneyWeek),
  OrdoSegment(value: MoneyPeriod.month, label: l10n.moneyMonth),
];

class _Total extends StatelessWidget {
  const new({required this.method, required this.flow});

  final PaymentMethod method;
  final MoneyFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget side(String label, Money money, String sign, Color color) =>
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
              Text(
                money.isZero ? money.format() : '$sign${money.format()}',
                style: OrdoTypography.head.copyWith(color: color),
              ),
            ],
          ),
        );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      padding: const EdgeInsets.all(OrdoSpacing.xlg),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccountMark(method, size: 48),
              const SizedBox(width: OrdoSpacing.md),
              Expanded(
                child: OrdoAmount(
                  flow.net,
                  countFromZero: false,
                  mutedCurrency: true,
                  size: OrdoAmountSize.medium,
                ),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.lg),
          Row(
            children: [
              side(l10n.moneyIn, flow.income, '+', OrdoColors.success),
              side(l10n.moneyOut, flow.outcome, '−', OrdoColors.graphite),
            ],
          ),
        ],
      ),
    );
  }
}

/// Движение в списке. У первой строки дня — дата над карточкой.
class _MoveRow extends StatelessWidget {
  const new({
    required this.move,
    required this.index,
    required this.count,
    required this.newDay,
    required this.lastOfDay,
  });

  final MoneyMove move;
  final int index;
  final int count;
  final bool newDay;
  final bool lastOfDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final at = move.at.toLocal();
    final kind = switch (move.kind) {
      FlowKind.sale => l10n.moneyFlowSale,
      FlowKind.debtPayment => l10n.moneyFlowDebt,
      FlowKind.refund => l10n.moneyFlowRefund,
      FlowKind.expense => l10n.moneyFlowExpense,
    };
    final category = ExpenseCategory.values
        .where((c) => move.kind == FlowKind.expense && c.name == move.title)
        .firstOrNull;
    final title = category == null ? move.title : expenseLabel(l10n, category);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (newDay)
          OrdoSectionHeader(
            DateUtils.isSameDay(at, DateTime.now())
                ? l10n.moneyToday
                : debtDay(at),
          ),
        OrdoGroupItem(
          index: newDay ? 0 : 1,
          // Карточка закрывается на последней строке дня.
          count: lastOfDay ? (newDay ? 1 : 2) : 3,
          child: OrdoRow(
            leading: OrdoIconTile(switch (move.kind) {
              FlowKind.sale => OrdoIcons.receiptLongOutlined,
              FlowKind.debtPayment => OrdoIcons.handshakeOutlined,
              FlowKind.refund => OrdoIcons.undo,
              FlowKind.expense => OrdoIcons.arrowUpward,
            }, color: move.isIncome ? OrdoColors.primary : OrdoColors.offline),
            title: title ?? kind,
            subtitle: [
              if (title != null) kind,
              DateFormat.Hm('ru').format(at),
            ].join(' · '),
            trailing: Text(
              '${move.isIncome ? '+' : '−'}${move.amount.format()}',
              style: OrdoTypography.head.copyWith(
                color: move.isIncome ? OrdoColors.success : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
