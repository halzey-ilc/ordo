import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Полоса из двух способов оплаты с шафрановым разделителем.
class CashierSplitSlider extends ConsumerWidget {
  const new({required this.state, super.key});

  final CashierState state;

  static const double _height = 52;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final first = state.methods.first;
    final second = state.methods.last;
    final total = state.toPay.amountMinor;
    final firstAmount = state.payments[first]!;
    final secondAmount = state.payments[second]!;
    final share = total <= 0
        ? 0.5
        : (firstAmount.amountMinor / total).clamp(0.0, 1.0);

    void setShare(double value) {
      // До сома: тыйыны при делении оплаты никому не нужны.
      final som = (total * value.clamp(0.0, 1.0) / 100).round();
      vm.setAmount(first, Money(som * 100, Currency.kgs));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void drag(Offset local) => setShare(local.dx / width);
        return Semantics(
          slider: true,
          label: paymentLabel(l10n, first),
          value: firstAmount.format(),
          increasedValue: (firstAmount + Money.major(1000, Currency.kgs))
              .format(),
          decreasedValue: (firstAmount - Money.major(1000, Currency.kgs))
              .format(),
          onIncrease: () => setShare(share + 100000 / (total == 0 ? 1 : total)),
          onDecrease: () => setShare(share - 100000 / (total == 0 ? 1 : total)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) => drag(d.localPosition),
            onHorizontalDragUpdate: (d) => drag(d.localPosition),
            onTapUp: (d) => drag(d.localPosition),
            child: SizedBox(
              height: _height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: OrdoColors.surface,
                        borderRadius: OrdoRadii.pillAll,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: width * share,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: OrdoColors.primary,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(_height / 2),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          _SplitLabel(
                            method: paymentLabel(l10n, first),
                            amount: firstAmount.format(),
                            onDark: share > 0.25,
                          ),
                          const Spacer(),
                          _SplitLabel(
                            method: paymentLabel(l10n, second),
                            amount: secondAmount.format(),
                            onDark: share > 0.75,
                            end: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: (width * share - 14).clamp(0, width - 28),
                    top: 4,
                    child: Container(
                      width: 28,
                      height: 44,
                      decoration: BoxDecoration(
                        color: OrdoColors.accent,
                        borderRadius: OrdoRadii.mdAll,
                        border: Border.all(color: OrdoColors.surface, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 2,
                        height: 14,
                        color: OrdoColors.graphite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SplitLabel extends StatelessWidget {
  const new({
    required this.method,
    required this.amount,
    required this.onDark,
    this.end = false,
  });

  final String method;
  final String amount;
  final bool onDark;
  final bool end;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        method,
        style: OrdoTypography.caption.copyWith(
          fontSize: 12,
          color: onDark ? OrdoColors.onPrimaryMuted : OrdoColors.muted,
        ),
      ),
      Text(
        amount,
        style: OrdoTypography.head.copyWith(
          color: onDark ? OrdoColors.onGraphite : OrdoColors.graphite,
        ),
      ),
    ],
  );
}

/// Суммы смешанной оплаты: все способы, кроме последнего, вводятся
/// вручную, последний получает остаток.
class CashierSplits extends ConsumerWidget {
  const new({required this.state, super.key});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final payments = state.payments;
    return OrdoCard(
      child: Column(
        children: [
          for (final (i, method) in state.methods.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xxs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      paymentLabel(l10n, method),
                      style: OrdoTypography.body,
                    ),
                  ),
                  if (i == state.methods.length - 1)
                    Text(
                      payments[method]!.format(),
                      style: OrdoTypography.amountSmall.copyWith(
                        color: payments[method]!.isNegative
                            ? OrdoColors.danger
                            : null,
                      ),
                    )
                  else
                    SizedBox(
                      width: 140,
                      child: _AmountField(
                        key: ValueKey(method),
                        initial: state.amounts[method],
                        onChanged: (value) => ref
                            .read(cashierViewModelProvider.notifier)
                            .setAmount(
                              method,
                              value ?? const Money.zero(Currency.kgs),
                            ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AmountField extends StatefulWidget {
  const new({required this.initial, required this.onChanged, super.key});

  final Money? initial;
  final ValueChanged<Money?> onChanged;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  late final _controller = TextEditingController(
    text: switch (widget.initial) {
      final m? when !m.isZero => '${m.amountMinor ~/ 100}',
      _ => '',
    },
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    keyboardType: TextInputType.number,
    textAlign: TextAlign.right,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    style: OrdoTypography.amountSmall,
    decoration: const InputDecoration(
      isDense: true,
      suffixText: 'сом',
      border: OutlineInputBorder(borderRadius: OrdoRadii.mdAll),
    ),
    onChanged: (value) => widget.onChanged(parseSom(value)),
  );
}

/// Покупатель и условия долга или рассрочки.
class CashierDebtCard extends ConsumerWidget {
  const new({required this.state, super.key});

  final CashierState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final terms = state.debtTerms ?? const DebtTerms(installment: false);
    final customer = state.customer;
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(OrdoIcons.personOutline),
            title: Text(
              customer?.name ?? l10n.cashierPickCustomer,
              style: OrdoTypography.label,
            ),
            subtitle: customer?.phone == null
                ? null
                : Text(customer!.phone!, style: OrdoTypography.caption),
            trailing: const Icon(OrdoIcons.chevronRight),
            onTap: () async {
              final picked = await showCustomerSheet(context, customer);
              if (picked != null) vm.setCustomer(picked);
            },
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoSegmentedControl<bool>(
            segments: [
              OrdoSegment(value: false, label: l10n.cashierDebt),
              OrdoSegment(value: true, label: l10n.cashierInstallment),
            ],
            selected: terms.installment,
            onChanged: (installment) => vm.setDebtTerms(
              DebtTerms(installment: installment, months: installment ? 3 : 1),
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          if (terms.installment)
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final months in const [2, 3, 6, 9, 12])
                  OrdoChip(
                    label: l10n.cashierMonths(months),
                    selected: terms.months == months,
                    onSelected: (_) => vm.setDebtTerms(
                      DebtTerms(installment: true, months: months),
                    ),
                  ),
              ],
            )
          else
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final days in const [7, 14, 30])
                  OrdoChip(
                    label: l10n.cashierDays(days),
                    selected:
                        terms.dueDate != null &&
                        _daysFromNow(terms.dueDate!) == days,
                    onSelected: (_) => vm.setDebtTerms(
                      DebtTerms(
                        installment: false,
                        dueDate: DateTime.now().add(Duration(days: days)),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static int _daysFromNow(DateTime date) =>
      (date.difference(DateTime.now()).inHours / 24).round();
}
