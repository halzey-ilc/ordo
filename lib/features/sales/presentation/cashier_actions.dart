import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_done_screen.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Коробка с камеры кассы: телефон или товар сразу в чек, модель без IMEI —
/// с выбором экземпляра.
Future<void> scanIntoCart(
  BuildContext context,
  WidgetRef ref,
  ScanRead read,
) async {
  // Ещё один код телефона, который уже в чеке: второй SIM или штрихкод.
  if (read.companion != null) return;
  final l10n = AppLocalizations.of(context);
  final vm = ref.read(cashierViewModelProvider.notifier);
  if (read.hasManyPhones) {
    cashierToast(context, l10n.receiptErrorManyPhones);
    await scanFeedback(ok: false);
    return;
  }
  // Сначала IMEI: он называет именно этот телефон. Не нашли по первому —
  // в складе мог быть записан второй.
  final codes = read.imeis.isEmpty
      ? [read.best]
      : [for (final i in read.imeis) i.value];
  var last = CashierScan.notFound;
  for (final code in codes) {
    final (result, variant) = await vm.onCode(code);
    if (!context.mounted) return;
    if (result == CashierScan.added) {
      await scanFeedback(ok: true);
      return;
    }
    if (result == CashierScan.pickUnit) {
      await scanFeedback(ok: true);
      if (!context.mounted) return;
      await addToCart(context, ref, variant!);
      return;
    }
    last = result;
    if (result == CashierScan.alreadyInCart) break;
  }
  cashierToast(context, switch (last) {
    CashierScan.notOnHand => l10n.cashierNotOnHand,
    CashierScan.alreadyInCart => l10n.cashierAlreadyInCart,
    _ => l10n.cashierNotFound,
  });
  await scanFeedback(ok: false);
}

/// Товар в чек; у модели телефона сначала выбор экземпляра по IMEI.
Future<void> addToCart(
  BuildContext context,
  WidgetRef ref,
  StockVariant variant,
) async {
  final vm = ref.read(cashierViewModelProvider.notifier);
  if (!variant.isSerial) return vm.addVariant(variant);
  final location = ref.read(currentLocationProvider);
  if (location == null) return;
  final units = await ref
      .read(saleRepositoryProvider)
      .unitsOnHand(location.id, variant.variantId);
  if (!context.mounted) return;
  final taken = {
    for (final line in ref.read(cashierViewModelProvider).lines) ?line.unitId,
  };
  final free = [
    for (final u in units)
      if (!taken.contains(u.id)) u,
  ];
  if (free.isEmpty) {
    cashierToast(context, AppLocalizations.of(context).cashierNoUnits);
    return;
  }
  final unit = free.length == 1
      ? free.single
      : await showUnitPicker(context, variant, free);
  if (unit == null) return;
  vm.addUnit(variant, unit.id, unit.imei);
}

/// Провести продажу и показать «Продано».
Future<void> completeCart(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final result = await ref.read(cashierViewModelProvider.notifier).complete();
  if (!context.mounted) return;
  switch (result) {
    case Ok(:final value):
      await HapticFeedback.mediumImpact();
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => SaleDoneScreen(sale: value),
        ),
      );
    case Err(:final failure):
      cashierToast(context, saleFailureText(l10n, failure));
  }
}

void cashierToast(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

String paymentLabel(AppLocalizations l10n, PaymentMethod method) =>
    switch (method) {
      PaymentMethod.cash => l10n.payCash,
      PaymentMethod.mbank => l10n.payMbank,
      PaymentMethod.odengi => l10n.payOdengi,
      PaymentMethod.card => l10n.payCard,
      PaymentMethod.debt => l10n.payDebt,
    };

String saleFailureText(AppLocalizations l10n, SaleFailure failure) =>
    switch (failure) {
      CartEmpty() => l10n.saleErrorEmpty,
      PriceBelowMin(:final line) => l10n.saleErrorBelowMin(
        line.variant.title,
        line.variant.minPrice.format(),
      ),
      PaymentsMismatch(:final difference) => l10n.saleErrorMismatch(
        difference.format(),
      ),
      DebtNeedsCustomer() => l10n.saleErrorDebtCustomer,
      UnitNotAvailable() => l10n.saleErrorUnitGone,
      TradeInTooLarge() => l10n.saleErrorTradeIn,
      SaleNoLocation() => l10n.saleErrorNoLocation,
      DebtPaymentInvalid() => l10n.saleErrorDebtPayment,
    };
