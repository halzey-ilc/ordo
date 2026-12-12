import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Карточка после скана: найденный товар, новый IMEI без модели или
/// неизвестный код. Ошибки показывает строка над списком, не карточка.
class ReceiptPromptCard extends ConsumerWidget {
  const new({
    required this.prompt,
    required this.cost,
    required this.onPickModel,
    required this.onCreateProduct,
    super.key,
  });

  final ReceiptPrompt prompt;
  final TextEditingController cost;
  final VoidCallback onPickModel;
  final ValueChanged<String> onCreateProduct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(receiptViewModelProvider.notifier);
    final seesCosts = ref.watch(seesCostsProvider).value ?? false;
    final currency = ref.watch(
      receiptViewModelProvider.select((s) => s.currency),
    );
    final (title, color) = switch (prompt) {
      AddQuantityPrompt() => (l10n.receiptFound, OrdoColors.success),
      PickModelPrompt() => (l10n.receiptNewImei, OrdoColors.info),
      UnknownPrompt() => (l10n.receiptUnknown, OrdoColors.warning),
      final ErrorPrompt error => (
        receiptErrorText(l10n, error),
        OrdoColors.danger,
      ),
    };
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: OrdoTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          ...switch (prompt) {
            AddQuantityPrompt(:final variant, :final qty) => [
              Text(variant.title, style: OrdoTypography.subtitle),
              Text(
                l10n.receiptRetail(variant.salePrice.format()),
                style: OrdoTypography.bodySmall.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
              const SizedBox(height: OrdoSpacing.md),
              Row(
                children: [
                  if (seesCosts)
                    Expanded(
                      child: OrdoTextField(
                        label: l10n.receiptCostIn(currency.symbol),
                        controller: cost,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                        ],
                      ),
                    )
                  else
                    const Spacer(),
                  const SizedBox(width: OrdoSpacing.md),
                  _QtyStepper(value: qty, onChanged: vm.setPromptQty),
                ],
              ),
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(
                label: l10n.receiptAddToStock,
                onPressed: () {
                  vm.addQuantity(unitCost: parseAmount(cost.text, currency));
                  cost.clear();
                },
              ),
            ],
            PickModelPrompt(:final imei, :final more) => [
              if (more.isNotEmpty)
                Text(
                  l10n.receiptPickModelMore(more.length),
                  style: OrdoTypography.subhead.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              Text(imei.display, style: OrdoTypography.subtitle),
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(label: l10n.receiptPickModel, onPressed: onPickModel),
            ],
            UnknownPrompt(:final code) => [
              Text(code, style: OrdoTypography.subtitle),
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(
                label: l10n.receiptCreateProduct,
                onPressed: () => onCreateProduct(code),
              ),
            ],
            ErrorPrompt() => const <Widget>[],
          },
          const SizedBox(height: OrdoSpacing.sm),
          OrdoButton.secondary(
            label: l10n.receiptContinue,
            onPressed: vm.dismissPrompt,
          ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: value > 1 ? () => onChanged(value - 1) : null,
        icon: const Icon(OrdoIcons.remove),
      ),
      Text('$value', style: OrdoTypography.title),
      IconButton(
        onPressed: () => onChanged(value + 1),
        icon: const Icon(OrdoIcons.add),
      ),
    ],
  );
}

/// Валюта закупки и курс: телефоны часто берут за доллары. Курс
/// подставляется последний, его можно поправить под эту партию.
class ReceiptCurrencyRow extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ReceiptCurrencyRow> createState() => _ReceiptCurrencyRowState();
}

class _ReceiptCurrencyRowState extends ConsumerState<ReceiptCurrencyRow> {
  final _rate = TextEditingController();

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _onCurrency(Currency currency) {
    final latest = ref.read(usdRateProvider).value;
    ref
        .read(receiptViewModelProvider.notifier)
        .setCurrency(currency, latest: latest);
    final rate = ref.read(receiptViewModelProvider).rate;
    _rate.text = rate == null ? '' : _formatRate(rate);
  }

  static String _formatRate(FxRate rate) {
    final whole = rate.micros ~/ FxRate.scale;
    final fraction = (rate.micros % FxRate.scale)
        .toString()
        .padLeft(6, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return fraction.isEmpty ? '$whole' : '$whole,$fraction';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(receiptViewModelProvider);
    // Подписка держит курс загруженным к моменту выбора доллара.
    ref.watch(usdRateProvider);
    return Padding(
      padding: const EdgeInsets.only(top: OrdoSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: OrdoSegmentedControl<Currency>(
              segments: [
                OrdoSegment(value: Currency.kgs, label: l10n.receiptInSom),
                OrdoSegment(value: Currency.usd, label: l10n.receiptInUsd),
              ],
              selected: state.currency,
              onChanged: _onCurrency,
            ),
          ),
          if (state.currency != Currency.kgs) ...[
            const SizedBox(width: OrdoSpacing.md),
            Expanded(
              child: OrdoTextField(
                label: l10n.receiptRate,
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: state.hasRate ? null : l10n.receiptRateInvalid,
                onChanged: (value) => ref
                    .read(receiptViewModelProvider.notifier)
                    .setRate(
                      FxRate.parse(
                        value,
                        from: state.currency,
                        to: Currency.kgs,
                      ).valueOrNull,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Текст ошибки скана.
String receiptErrorText(AppLocalizations l10n, ErrorPrompt error) =>
    switch (error.reason) {
      ReceiptError.imeiInStock => l10n.receiptErrorImeiInStock(
        error.imei?.display ?? '',
      ),
      ReceiptError.imeiInBatch => l10n.receiptErrorImeiInBatch,
      ReceiptError.badImei => l10n.receiptErrorBadImei,
      ReceiptError.serialNeedsModel => l10n.receiptModelHint,
    };

/// Строка ошибки над списком (F-04): «Уже на складе · Повтор». Скан не
/// останавливается: продавец видит её и наводит на следующую коробку.
class ReceiptErrorRow extends StatelessWidget {
  const new({required this.error, required this.onDismiss, super.key});

  final ErrorPrompt error;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repeat =
        error.reason == ReceiptError.imeiInStock ||
        error.reason == ReceiptError.imeiInBatch;
    return ColoredBox(
      color: OrdoColors.warningContainer,
      child: OrdoRow(
        leading: const OrdoIconTile(
          OrdoIcons.priorityHigh,
          color: OrdoColors.warning,
        ),
        title: switch (error.reason) {
          ReceiptError.imeiInStock => l10n.receiptRepeatTitle,
          ReceiptError.imeiInBatch => l10n.receiptRepeatBatchTitle,
          _ => l10n.receiptErrorTitle,
        },
        subtitle: receiptErrorText(l10n, error),
        trailing: repeat
            ? OrdoBadge(l10n.receiptRepeat, tone: OrdoBadgeTone.warning)
            : null,
        onTap: onDismiss,
      ),
    );
  }
}

/// Принятая штука (F-04): галочка, хвост IMEI или количество, «Убрать».
class ReceiptScannedRow extends StatelessWidget {
  const new({required this.line, required this.onRemove, super.key});

  final ReceiptLine line;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imei = line.imei1;
    return OrdoRow(
      leading: const OrdoIconTile(OrdoIcons.check, color: OrdoColors.success),
      title: imei == null
          ? line.variant.title
          : l10n.receiptImeiTail(imei.value.substring(imei.value.length - 4)),
      subtitle: imei == null ? l10n.receiptQty(line.qty) : line.variant.title,
      trailing: TextButton(
        onPressed: onRemove,
        child: Text(l10n.receiptRemove),
      ),
    );
  }
}

/// Ручной ввод кода или IMEI, когда камера не берёт: в шторке, чтобы
/// клавиатура не закрывала список.
Future<String?> showManualCodeSheet(
  BuildContext context, {
  required bool imei,
}) {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController();
  return showOrdoSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OrdoColors.background,
    shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
    builder: (context) {
      void submit() => Navigator.of(context).pop(controller.text.trim());
      return Padding(
        padding: EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          OrdoSpacing.xl,
          OrdoSpacing.screen,
          MediaQuery.viewInsetsOf(context).bottom + OrdoSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OrdoTextField(
              label: imei ? l10n.receiptManualImei : l10n.receiptManualCode,
              controller: controller,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofocus: true,
              onSubmitted: (_) => submit(),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(label: l10n.receiptManualAdd, onPressed: submit),
          ],
        ),
      );
    },
  ).whenComplete(controller.dispose);
}
