import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/sales/domain/debt_book.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/account_screen.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/debt_tile.dart';
import 'package:ordo/features/sales/presentation/debtors_screen.dart';
import 'package:ordo/features/sales/presentation/expenses_screen.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/features/sales/presentation/money_view_model.dart';
import 'package:ordo/features/sales/presentation/payment_calendar_screen.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void _open(BuildContext context, Widget screen) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => screen));

/// «Деньги»: сколько пришло и на какие счета, кто должен и когда платит,
/// кому должны мы. Продавцу видны только долги покупателей.
class MoneyScreen extends ConsumerStatefulWidget {
  const new({required this.onReports, super.key});

  final VoidCallback onReports;

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  MoneyPeriod _period = MoneyPeriod.today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final manager = ref.watch(isManagerProvider).value ?? false;
    final debts = ref.watch(openDebtsProvider).value;
    final book = DebtBook(debts ?? const [], DateTime.now());
    final flow = manager
        ? ref.watch(moneyFlowProvider(_period)).value ?? const MoneyFlow([])
        : const MoneyFlow([]);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.tabBarClearance),
          children: [
            OrdoTabTitle(l10n.moneyTitle),
            if (manager) ...[
              _FlowCard(
                flow: flow,
                period: _period,
                onPeriod: (p) => setState(() => _period = p),
              ),
              OrdoSectionHeader(l10n.moneyAccounts),
              _Accounts(flow: flow, period: _period),
            ],
            // Пока база отвечает, пустое место не выдаём за «нет долгов».
            if (debts != null) ...[
              OrdoSectionHeader(l10n.moneyOwedToYou),
              if (debts.isEmpty)
                OrdoGroup(
                  children: [
                    OrdoRow(
                      leading: const OrdoIconTile(
                        OrdoIcons.check,
                        color: OrdoColors.success,
                      ),
                      title: l10n.moneyNoDebts,
                      subtitle: l10n.moneyNoDebtsHint,
                    ),
                  ],
                )
              else ...[
                _DebtCard(book: book),
                if (book.payments.isNotEmpty) ...[
                  OrdoSectionHeader(
                    l10n.moneyUpcoming,
                    trailing: _HeaderLink(
                      label: l10n.moneyCalendar,
                      onTap: () =>
                          _open(context, const PaymentCalendarScreen()),
                    ),
                  ),
                  OrdoGroup(
                    children: [
                      for (final p in book.payments.take(4))
                        DuePaymentTile(payment: p, today: book.today),
                    ],
                  ),
                ],
              ],
            ],
            const FloorPayablesSection(),
            if (manager) ...[
              const SizedBox(height: OrdoSpacing.xlg),
              OrdoGroup(
                children: [
                  OrdoRow(
                    leading: const OrdoIconTile(
                      OrdoIcons.paymentsOutlined,
                      color: OrdoColors.offline,
                    ),
                    title: l10n.moneyExpensesPeriod,
                    onTap: () => _open(context, const ExpensesScreen()),
                  ),
                  OrdoRow(
                    leading: const OrdoIconTile(OrdoIcons.barChart),
                    title: l10n.moneyReports,
                    subtitle: l10n.moneyReportsHint,
                    onTap: widget.onReports,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ссылка справа от подписи группы. Зона нажатия выше самой подписи.
class _HeaderLink extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
      child: Text(
        label,
        style: OrdoTypography.label.copyWith(color: OrdoColors.primary),
      ),
    ),
  );
}

/// Главная плита: итог периода, пришло и ушло, доли счетов.
class _FlowCard extends StatelessWidget {
  const new({required this.flow, required this.period, required this.onPeriod});

  final MoneyFlow flow;
  final MoneyPeriod period;
  final ValueChanged<MoneyPeriod> onPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dim = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );
    Widget side(String label, Money money, String sign) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: dim),
          Text(
            money.isZero ? money.format() : '$sign${money.format()}',
            style: OrdoTypography.head.copyWith(color: OrdoColors.onGraphite),
          ),
        ],
      ),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          child: OrdoSegmentedControl(
            segments: moneyPeriodSegments(l10n),
            selected: period,
            onChanged: onPeriod,
          ),
        ),
        const SizedBox(height: OrdoSpacing.md),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          padding: const EdgeInsets.all(OrdoSpacing.xlg),
          decoration: const BoxDecoration(
            gradient: OrdoGradients.primary,
            borderRadius: OrdoRadii.xlAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.moneyNet, style: dim),
              OrdoAmount(
                flow.net,
                countFromZero: false,
                color: OrdoColors.onGraphite,
              ),
              const SizedBox(height: OrdoSpacing.lg),
              ShareBar(
                parts: [
                  for (final m in moneyAccounts)
                    (
                      color: Color.lerp(
                        accountColor(m),
                        OrdoColors.surface,
                        0.45,
                      )!,
                      amount: flow.netBy(m),
                    ),
                ],
              ),
              const SizedBox(height: OrdoSpacing.lg),
              Row(
                children: [
                  side(l10n.moneyIn, flow.income, '+'),
                  side(l10n.moneyOut, flow.outcome, '−'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Счета сеткой два на два: знак, название, движение за период.
class _Accounts extends StatelessWidget {
  const new({required this.flow, required this.period});

  final MoneyFlow flow;
  final MoneyPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget tile(int i) {
      final method = moneyAccounts[i];
      final net = flow.netBy(method);
      return Expanded(
        child: Pressable(
          onPressed: () =>
              _open(context, AccountScreen(method: method, period: period)),
          child: Container(
            padding: const EdgeInsets.all(OrdoSpacing.md),
            decoration: const BoxDecoration(
              color: OrdoColors.surface,
              borderRadius: OrdoRadii.lgAll,
            ),
            child: Row(
              children: [
                AccountMark(method),
                const SizedBox(width: OrdoSpacing.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paymentLabel(l10n, method),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: OrdoPrice(net, style: OrdoTypography.head),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      child: Column(
        children: [
          for (var i = 0; i < moneyAccounts.length; i += 2) ...[
            if (i > 0) const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                tile(i),
                const SizedBox(width: OrdoSpacing.sm),
                tile(i + 1),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// «Вам должны»: сумма ведёт ко всем должникам, просрочка и неделя —
/// сразу к нужным.
class _DebtCard extends StatelessWidget {
  const new({required this.book});

  final DebtBook book;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clients = book.debts.map((d) => d.customerName).toSet().length;
    Widget part(
      String label,
      Money money,
      DebtFilter filter,
      Color background,
      Color color,
    ) => Expanded(
      child: Pressable(
        onPressed: () => _open(context, DebtorsScreen(initial: filter)),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: OrdoSpacing.md,
            vertical: OrdoSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            color: money.isZero ? OrdoColors.background : background,
            borderRadius: OrdoRadii.mdAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: OrdoPrice(
                  money,
                  style: OrdoTypography.head.copyWith(
                    color: money.isZero ? OrdoColors.muted : color,
                  ),
                  unitColor: money.isZero ? OrdoColors.muted : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
      ),
      padding: const EdgeInsets.all(OrdoSpacing.md),
      child: Column(
        children: [
          Pressable(
            onPressed: () => _open(context, const DebtorsScreen()),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xs,
                OrdoSpacing.xs,
                OrdoSpacing.xs,
                OrdoSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OrdoAmount(
                          book.total,
                          countFromZero: false,
                          mutedCurrency: true,
                          size: OrdoAmountSize.medium,
                        ),
                        Text(
                          l10n.debtsClients(clients),
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(OrdoIcons.chevronRight, color: OrdoColors.chevron),
                ],
              ),
            ),
          ),
          Row(
            children: [
              part(
                l10n.moneyOverdueShort,
                book.overdueTotal,
                DebtFilter.overdue,
                OrdoColors.dangerContainer,
                OrdoColors.danger,
              ),
              const SizedBox(width: OrdoSpacing.sm),
              part(
                l10n.moneyWeekDue,
                book.weekTotal,
                DebtFilter.week,
                OrdoColors.primaryContainer,
                OrdoColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
