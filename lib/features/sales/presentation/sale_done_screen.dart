import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_screen.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Продажа проведена: сумма, способы оплаты, чек в WhatsApp.
class SaleDoneScreen extends StatelessWidget {
  const new({required this.sale, super.key});

  final CompletedSale sale;

  @override
  Widget build(BuildContext context) =>
      // Фон тёмный: значки строки состояния светлые, иначе их не видно.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = sale.draft;
    final phone = draft.customer?.phone;
    return Scaffold(
      backgroundColor: OrdoColors.graphite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: OrdoColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 40,
                    color: OrdoColors.graphite,
                  ),
                ),
              ),
              const SizedBox(height: OrdoSpacing.lg),
              Text(
                l10n.saleDoneTitle,
                textAlign: TextAlign.center,
                style: OrdoTypography.title.copyWith(
                  color: OrdoColors.onGraphite,
                ),
              ),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                draft.toPay.format(),
                textAlign: TextAlign.center,
                style: OrdoTypography.headline.copyWith(color: OrdoColors.lime),
              ),
              const SizedBox(height: OrdoSpacing.lg),
              for (final MapEntry(:key, :value) in draft.payments.entries)
                _Row(label: paymentLabel(l10n, key), value: value.format()),
              if (draft.tradeIn case final t?)
                _Row(
                  label: l10n.cashierTradeInLine(t.variant.title),
                  value: t.valuation.format(),
                ),
              if (draft.debtTerms case final terms? when terms.installment)
                _Row(
                  label: l10n.cashierInstallment,
                  value: l10n.cashierMonths(terms.months),
                ),
              const Spacer(),
              if (phone != null) ...[
                OrdoButton.secondary(
                  label: l10n.saleDoneWhatsApp,
                  icon: Icons.chat_outlined,
                  onPressed: () => openWhatsApp(phone, _receipt(l10n)),
                ),
                const SizedBox(height: OrdoSpacing.sm),
              ],
              OrdoButton(
                label: l10n.saleDoneNext,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _receipt(AppLocalizations l10n) {
    final draft = sale.draft;
    final lines = [
      for (final line in draft.lines)
        [
          line.variant.title,
          if (line.imei case final imei?) '(IMEI $imei)',
          if (line.qty > 1) 'x${line.qty}',
          '— ${line.total.format()}',
        ].join(' '),
      if (draft.tradeIn case final t?)
        'Trade-in ${t.variant.title} — ${(-t.valuation).format()}',
      l10n.saleReceiptTotal(draft.toPay.format()),
      if (draft.payments[PaymentMethod.debt] case final debt?)
        l10n.saleReceiptDebt(debt.format()),
      for (final line in draft.lines)
        if (line.variant.warrantyMonths case final m?)
          l10n.saleReceiptWarranty(line.variant.title, m),
    ];
    return lines.join('\n');
  }
}

class _Row extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
          ),
        ),
        Text(
          value,
          style: OrdoTypography.label.copyWith(color: OrdoColors.onGraphite),
        ),
      ],
    ),
  );
}
