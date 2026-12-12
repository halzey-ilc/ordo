import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/debt_book.dart';
import 'package:ordo/features/sales/presentation/debt_tile.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/features/sales/presentation/money_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Календарь платежей: в какой день, от кого и сколько ждём.
class PaymentCalendarScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PaymentCalendarScreen> createState() =>
      _PaymentCalendarScreenState();
}

class _PaymentCalendarScreenState extends ConsumerState<PaymentCalendarScreen> {
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  late DateTime _day = _today;

  void _move(int months) => setState(() {
    _month = DateUtils.addMonthsToMonthDate(_month, months);
    _day = DateUtils.isSameMonth(_month, _today) ? _today : _month;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final book = DebtBook(
      ref.watch(openDebtsProvider).value ?? const [],
      _today,
    );
    final totals = book.monthTotals(_month);
    final payments = book.on(_day);
    final late = book.overdue;
    final monthDue = Money.sum(totals.values, Currency.kgs).format();
    final month = DateFormat('LLLL y', 'ru').format(_month);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.calendarTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xxl),
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            padding: const EdgeInsets.all(OrdoSpacing.md),
            decoration: const BoxDecoration(
              color: OrdoColors.surface,
              borderRadius: OrdoRadii.xlAll,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: OrdoSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${month[0].toUpperCase()}${month.substring(1)}',
                            style: OrdoTypography.head,
                          ),
                          Text(
                            '${l10n.calendarMonthDue}: $monthDue',
                            style: OrdoTypography.footnote.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.calendarPrev,
                      onPressed: () => _move(-1),
                      icon: const Icon(OrdoIcons.chevronLeft),
                    ),
                    IconButton(
                      tooltip: l10n.calendarNext,
                      onPressed: () => _move(1),
                      icon: const Icon(OrdoIcons.chevronRight),
                    ),
                  ],
                ),
                const SizedBox(height: OrdoSpacing.sm),
                AnimatedSwitcher(
                  duration: OrdoMotion.of(context, OrdoMotion.fast),
                  child: _MonthGrid(
                    key: ValueKey(_month),
                    month: _month,
                    today: _today,
                    selected: _day,
                    totals: totals,
                    onDay: (day) => setState(() => _day = day),
                  ),
                ),
              ],
            ),
          ),
          OrdoSectionHeader(
            DateUtils.isSameDay(_day, _today) ? l10n.moneyToday : debtDay(_day),
          ),
          AnimatedSwitcher(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            child: OrdoGroup(
              key: ValueKey(_day),
              children: [
                if (payments.isEmpty)
                  OrdoRow(
                    leading: const OrdoIconTile(
                      OrdoIcons.check,
                      color: OrdoColors.offline,
                    ),
                    title: l10n.calendarDayEmpty,
                  ),
                for (final p in payments)
                  DuePaymentTile(payment: p, today: _today),
              ],
            ),
          ),
          if (late.isNotEmpty) ...[
            OrdoSectionHeader(l10n.calendarOverdue),
            OrdoGroup(
              children: [
                for (final p in late) DuePaymentTile(payment: p, today: _today),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Сетка месяца с понедельника. Под числом — точка, если ждём платёж:
/// красная — срок прошёл.
class _MonthGrid extends StatelessWidget {
  const new({
    required this.month,
    required this.today,
    required this.selected,
    required this.totals,
    required this.onDay,
    super.key,
  });

  final DateTime month;
  final DateTime today;
  final DateTime selected;
  final Map<int, Money> totals;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final before = month.weekday - DateTime.monday;
    final weeks = ((before + days) / 7).ceil();
    final names = DateFormat('E', 'ru');
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  // 1 января 2024 — понедельник.
                  names.format(DateTime(2024, 1, i + 1)),
                  textAlign: TextAlign.center,
                  style: OrdoTypography.caption.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ),
          ],
        ),
        for (var w = 0; w < weeks; w++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _cell(context, w * 7 + i - before + 1, days)),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int number, int days) {
    if (number < 1 || number > days) return const SizedBox(height: 48);
    final day = DateTime(month.year, month.month, number);
    final total = totals[number];
    final chosen = day == selected;
    final isToday = day == today;
    final dot = total == null
        ? OrdoColors.transparent
        : chosen
        ? OrdoColors.accent
        : day.isBefore(today)
        ? OrdoColors.danger
        : OrdoColors.primary;
    return Semantics(
      selected: chosen,
      label: total == null
          ? debtDay(day)
          : '${debtDay(day)}, ${total.format()}',
      excludeSemantics: true,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onDay(day),
        child: SizedBox(
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: OrdoMotion.of(context, OrdoMotion.fast),
              curve: OrdoMotion.curve,
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: chosen
                    ? OrdoColors.primary
                    : isToday
                    ? OrdoColors.primaryContainer
                    : OrdoColors.transparent,
                borderRadius: OrdoRadii.mdAll,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$number',
                    style: OrdoTypography.label.copyWith(
                      color: chosen
                          ? OrdoColors.onGraphite
                          : isToday
                          ? OrdoColors.primary
                          : OrdoColors.graphite,
                    ),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
