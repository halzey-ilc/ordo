import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/debt_payment_sheet.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Напоминание в WhatsApp готовым текстом. Нажать «отправить» остаётся
/// человеку.
Future<void> remindDebt(BuildContext context, DebtSummary debt) async {
  final l10n = AppLocalizations.of(context);
  final phone = debt.customerPhone;
  if (phone == null) return cashierToast(context, l10n.debtNoPhone);
  final late = debt.overdueAmount(DateTime.now());
  await openWhatsApp(
    phone,
    l10n.debtReminderText(
      debt.customerName,
      (late.isPositive ? late : debt.nextAmount ?? debt.rest).format(),
    ),
  );
}

Future<void> callDebtor(BuildContext context, DebtSummary debt) async {
  final phone = debt.customerPhone;
  if (phone == null) {
    return cashierToast(context, AppLocalizations.of(context).debtNoPhone);
  }
  await callPhone(phone);
}

/// Принять платёж: сумма, счёт, запись в базу.
Future<void> acceptDebtPayment(
  BuildContext context,
  WidgetRef ref,
  DebtSummary debt,
) async {
  final l10n = AppLocalizations.of(context);
  final picked = await showDebtPaymentSheet(context, debt);
  if (picked == null || !context.mounted) return;
  final (method, amount) = picked;
  final result = await ref
      .read(saleRepositoryProvider)
      .payDebt(debt.id, method, amount);
  if (!context.mounted) return;
  cashierToast(context, switch (result) {
    Ok() => l10n.debtPaid,
    Err(:final failure) => saleFailureText(l10n, failure),
  });
}
