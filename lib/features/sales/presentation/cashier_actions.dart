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

/// Код со сканера кассы: товар сразу в чек, телефон — с выбором экземпляра.
/// [quiet] — режим «Пачка»: камера видит и лишние коды коробки, о них молчим.
Future<bool> scanIntoCart(
  BuildContext context,
  WidgetRef ref,
  String code, {
  bool quiet = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final (result, variant) = await ref
      .read(cashierViewModelProvider.notifier)
      .onCode(code);
  if (!context.mounted) return false;
  switch (result) {
    case CashierScan.added:
      await scanFeedback(ok: true);
      return true;
    case _ when quiet:
      return false;
    case CashierScan.pickUnit:
      await scanFeedback(ok: true);
      if (!context.mounted) return false;
      await addToCart(context, ref, variant!);
      return true;
    case CashierScan.notFound:
      cashierToast(context, l10n.cashierNotFound);
    case CashierScan.notOnHand:
      cashierToast(context, l10n.cashierNotOnHand);
    case CashierScan.alreadyInCart:
      cashierToast(context, l10n.cashierAlreadyInCart);
  }
  await scanFeedback(ok: false);
  return false;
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
