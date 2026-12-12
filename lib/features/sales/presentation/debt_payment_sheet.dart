import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/money_parts.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Сумма и счёт платежа по долгу. `null` — закрыли.
Future<(PaymentMethod, Money)?> showDebtPaymentSheet(
  BuildContext context,
  DebtSummary debt,
) => showOrdoSheet<(PaymentMethod, Money)>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _DebtPaymentSheet(debt: debt),
  ),
);

class _DebtPaymentSheet extends StatefulWidget {
  const new({required this.debt});

  final DebtSummary debt;

  @override
  State<_DebtPaymentSheet> createState() => _DebtPaymentSheetState();
}

class _DebtPaymentSheetState extends State<_DebtPaymentSheet> {
  late final _amount = TextEditingController(text: _text(_usual));
  PaymentMethod _method = PaymentMethod.cash;

  /// Что обычно несут: просроченное целиком, иначе ближайший платёж.
  Money get _usual {
    final late = widget.debt.overdueAmount(DateTime.now());
    return late.isPositive ? late : widget.debt.nextAmount ?? widget.debt.rest;
  }

  static String _text(Money money) => '${money.amountMinor ~/ 100}';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _set(Money money) => setState(() => _amount.text = _text(money));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final debt = widget.debt;
    final amount = parseSom(_amount.text);
    final tooMuch = amount != null && amount > debt.rest;
    final valid = amount != null && amount.isPositive && !tooMuch;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.screen,
        0,
        OrdoSpacing.screen,
        OrdoSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(debt.customerName, style: OrdoTypography.title2),
          Text(
            l10n.debtRestOf(debt.rest.format(), debt.principal.format()),
            style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoTextField(
            label: l10n.debtPayAmount,
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            errorText: tooMuch ? l10n.debtPayTooMuch : null,
            onChanged: (_) => setState(() {}),
          ),
          if (_usual != debt.rest)
            Wrap(
              spacing: OrdoSpacing.sm,
              children: [
                OrdoChip(
                  label: '${l10n.debtPayStep} · ${_usual.format()}',
                  selected: amount == _usual,
                  onSelected: (_) => _set(_usual),
                ),
                OrdoChip(
                  label: l10n.debtPayAll,
                  selected: amount == debt.rest,
                  onSelected: (_) => _set(debt.rest),
                ),
              ],
            ),
          const SizedBox(height: OrdoSpacing.md),
          Text(
            l10n.debtPayMethod,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Row(
            children: [
              for (final (i, method) in moneyAccounts.indexed) ...[
                if (i > 0) const SizedBox(width: OrdoSpacing.sm),
                Expanded(
                  child: _MethodTile(
                    method: method,
                    selected: _method == method,
                    onTap: () => setState(() => _method = method),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: OrdoSpacing.xlg),
          OrdoButton(
            label: l10n.debtPayAccept,
            onPressed: valid
                ? () => Navigator.of(context).pop((_method, amount))
                : null,
          ),
        ],
      ),
    );
  }
}

/// Счёт плиткой: знак и название. Выбранный — в рамке.
class _MethodTile extends StatelessWidget {
  const new({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Pressable(
      onPressed: onTap,
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.fast),
        curve: OrdoMotion.curve,
        height: 88,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? OrdoColors.primaryContainer : OrdoColors.surface,
          borderRadius: OrdoRadii.mdAll,
          border: Border.all(
            color: selected ? OrdoColors.primary : OrdoColors.transparent,
            width: OrdoSizes.focusBorderWidth,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AccountMark(method, size: 36),
            const SizedBox(height: OrdoSpacing.xs + 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                paymentLabel(AppLocalizations.of(context), method),
                style: OrdoTypography.caption,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
