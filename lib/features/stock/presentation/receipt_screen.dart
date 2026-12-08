import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/imei_ocr.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_picker.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Приход: скан штрихкодов и IMEI подряд, затем проведение одним документом.
class ReceiptScreen extends ConsumerStatefulWidget {
  const new({required this.onClose, required this.onCreateProduct, super.key});

  final VoidCallback onClose;

  /// Код не найден: открыть создание товара.
  final ValueChanged<String> onCreateProduct;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  final _manual = TextEditingController();
  final _cost = TextEditingController();

  @override
  void dispose() {
    _manual.dispose();
    _cost.dispose();
    super.dispose();
  }

  ReceiptViewModel get _vm => ref.read(receiptViewModelProvider.notifier);

  Future<void> _onCode(String code) async {
    final feedback = await _vm.onCode(code);
    await scanFeedback(ok: feedback != ScanFeedback.error);
  }

  Future<void> _onImeis(List<Imei> imeis) async {
    final feedback = await _vm.onImeis(imeis);
    await scanFeedback(ok: feedback != ScanFeedback.error);
  }

  Future<void> _pickModel() async {
    final variant = await showVariantPicker(context, serial: true);
    if (variant != null) _vm.setModel(variant);
  }

  Future<void> _post() async {
    final l10n = AppLocalizations.of(context);
    final count = ref.read(receiptViewModelProvider).count;
    final result = await _vm.post();
    if (!mounted) return;
    final message = switch (result.failureOrNull) {
      null => l10n.receiptPosted(count),
      ImeiInStock(:final imei) => l10n.receiptErrorImeiInStock(imei.display),
      SerialNeedsImei() => l10n.receiptErrorNeedsImei,
      NoWorkLocation() => l10n.receiptErrorNoLocation,
      ReceiptEmpty() => l10n.receiptErrorEmpty,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    if (result.isOk) widget.onClose();
  }

  @override
  Widget build(BuildContext context) =>
      // Фон тёмный: значки строки состояния светлые, иначе их не видно.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(receiptViewModelProvider);
    final location = ref.watch(currentLocationProvider);
    return Scaffold(
      backgroundColor: OrdoColors.graphite,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CodeScanner(onCode: _onCode, paused: state.prompt != null),
                  Positioned(
                    top: OrdoSpacing.sm,
                    // Правый угол занят фонариком сканера.
                    right: OrdoSpacing.sm + 48,
                    child: OcrImeiButton(dark: true, onImeis: _onImeis),
                  ),
                  Positioned(
                    top: OrdoSpacing.sm,
                    left: OrdoSpacing.sm,
                    child: IconButton(
                      tooltip: l10n.commonClose,
                      onPressed: widget.onClose,
                      icon: const Icon(
                        Icons.close,
                        color: OrdoColors.onGraphite,
                      ),
                    ),
                  ),
                  Positioned(
                    top: OrdoSpacing.md,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: _Pill(
                        text: l10n.receiptAddedCount(state.count),
                        dot: true,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: OrdoSpacing.md,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: _ModeTabs(
                        mode: state.mode,
                        onChanged: _vm.setMode,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 6,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: OrdoColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(OrdoRadii.xl),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.all(OrdoSpacing.screen),
                  children: [
                    if (location != null)
                      Text(
                        l10n.receiptLocation(location.name),
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    if (ref.watch(seesCostsProvider).value ?? false)
                      const _CurrencyRow(),
                    const SizedBox(height: OrdoSpacing.sm),
                    if (state.prompt case final prompt?)
                      _PromptCard(
                        prompt: prompt,
                        cost: _cost,
                        onPickModel: _pickModel,
                        onCreateProduct: widget.onCreateProduct,
                      )
                    else
                      _ModelRow(model: state.model, onPick: _pickModel),
                    const SizedBox(height: OrdoSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OrdoTextField(
                            label: state.mode == ScanMode.imei
                                ? l10n.receiptManualImei
                                : l10n.receiptManualCode,
                            controller: _manual,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (value) {
                              _manual.clear();
                              unawaited(_onCode(value));
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: OrdoSpacing.md),
                    for (final (index, line) in state.lines.indexed)
                      _LineTile(
                        line: line,
                        highlighted:
                            line.imei1?.value == state.lastAdded ||
                            (!line.variant.isSerial &&
                                line.variant.variantId == state.lastAdded),
                        onRemove: () => _vm.removeLine(index),
                      ),
                    const SizedBox(height: OrdoSpacing.md),
                    OrdoButton(
                      label: state.isPosting
                          ? l10n.receiptPosting
                          : l10n.receiptPost(state.count),
                      onPressed:
                          state.lines.isEmpty ||
                              state.isPosting ||
                              !state.hasRate
                          ? null
                          : _post,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const new({required this.text, this.dot = false});

  final String text;
  final bool dot;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.md,
      vertical: OrdoSpacing.xs + 2,
    ),
    decoration: const BoxDecoration(
      color: Color(0xB30D0F14),
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dot) ...[
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: OrdoColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: OrdoSpacing.xs + 2),
        ],
        Text(
          text,
          style: OrdoTypography.caption.copyWith(color: OrdoColors.onGraphite),
        ),
      ],
    ),
  );
}

class _ModeTabs extends StatelessWidget {
  const new({required this.mode, required this.onChanged});

  final ScanMode mode;
  final ValueChanged<ScanMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        color: Color(0x990D0F14),
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in [
            (ScanMode.barcode, l10n.receiptModeBarcode),
            (ScanMode.imei, l10n.receiptModeImei),
          ])
            Pressable(
              onPressed: () => onChanged(value),
              child: AnimatedContainer(
                duration: OrdoMotion.of(context, OrdoMotion.fast),
                width: 104,
                padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.sm),
                decoration: BoxDecoration(
                  color: mode == value
                      ? OrdoColors.accent
                      : OrdoColors.transparent,
                  borderRadius: OrdoRadii.smAll,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.caption.copyWith(
                    color: mode == value
                        ? OrdoColors.graphite
                        : OrdoColors.onGraphite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModelRow extends StatelessWidget {
  const new({required this.model, required this.onPick});

  final StockVariant? model;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.receiptModel,
                  style: OrdoTypography.caption.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.xxs),
                Text(
                  model?.title ?? l10n.receiptModelHint,
                  style: OrdoTypography.subtitle,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onPick,
            child: Text(
              model == null ? l10n.receiptPickModel : l10n.receiptChangeModel,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromptCard extends ConsumerWidget {
  const new({
    required this.prompt,
    required this.cost,
    required this.onPickModel,
    required this.onCreateProduct,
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
      ErrorPrompt(:final reason, :final imei) => (
        switch (reason) {
          ReceiptError.imeiInStock => l10n.receiptErrorImeiInStock(
            imei?.display ?? '',
          ),
          ReceiptError.imeiInBatch => l10n.receiptErrorImeiInBatch,
          ReceiptError.badImei => l10n.receiptErrorBadImei,
          ReceiptError.serialNeedsModel => l10n.receiptModelHint,
        },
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
                  _Stepper(value: qty, onChanged: vm.setPromptQty),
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
            PickModelPrompt(:final imei) => [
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

class _Stepper extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: value > 1 ? () => onChanged(value - 1) : null,
        icon: const Icon(Icons.remove),
      ),
      Text('$value', style: OrdoTypography.title),
      IconButton(
        onPressed: () => onChanged(value + 1),
        icon: const Icon(Icons.add),
      ),
    ],
  );
}

class _LineTile extends StatelessWidget {
  const new({
    required this.line,
    required this.highlighted,
    required this.onRemove,
  });

  final ReceiptLine line;
  final bool highlighted;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.fast),
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.md,
          vertical: OrdoSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.lgAll,
          border: Border.all(
            color: highlighted ? OrdoColors.accent : OrdoColors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.variant.title, style: OrdoTypography.label),
                  Text(
                    line.imei1 != null
                        ? 'IMEI ${line.imei1!.display}'
                        : l10n.receiptQty(line.qty),
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (line.unitCost case final cost?)
              Text(cost.format(), style: OrdoTypography.bodySmall),
            IconButton(
              tooltip: l10n.receiptRemove,
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

/// Валюта закупки и курс: телефоны часто берут за доллары. Курс
/// подставляется последний, его можно поправить под эту партию.
class _CurrencyRow extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_CurrencyRow> createState() => _CurrencyRowState();
}

class _CurrencyRowState extends ConsumerState<_CurrencyRow> {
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
