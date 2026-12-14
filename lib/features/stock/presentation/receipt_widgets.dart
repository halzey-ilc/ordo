import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_art.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Новая коробка: такой модели ещё нет. Два ответа — завести или выбрать.
class ReceiptPromptCard extends StatelessWidget {
  const new({
    required this.prompt,
    required this.onPickModel,
    required this.onCreate,
    required this.onDismiss,
    super.key,
  });

  final ReceiptPrompt prompt;
  final VoidCallback onPickModel;
  final VoidCallback onCreate;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, code, more) = switch (prompt) {
      PickModelPrompt(:final imei, :final imei2, :final more) => (
        l10n.receiptNewPhone,
        [imei.display, ?imei2?.display].join('\n'),
        more.length,
      ),
      UnknownPrompt(:final code) => (l10n.receiptUnknown, code, 0),
      ErrorPrompt() => ('', '', 0),
    };
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.lg,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
        OrdoSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: OrdoTypography.head),
                    Text(
                      code,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.receiptContinue,
                onPressed: onDismiss,
                icon: const Icon(
                  OrdoIcons.close,
                  size: 20,
                  color: OrdoColors.muted,
                ),
              ),
            ],
          ),
          if (more > 0)
            Text(
              l10n.receiptPickModelMore(more),
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
          const SizedBox(height: OrdoSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(right: OrdoSpacing.sm),
            child: Row(
              spacing: OrdoSpacing.sm,
              children: [
                Expanded(
                  child: OrdoButton.small(
                    label: l10n.receiptCreateProduct,
                    variant: OrdoButtonVariant.primary,
                    expand: true,
                    onPressed: onCreate,
                  ),
                ),
                if (prompt is PickModelPrompt)
                  Expanded(
                    child: OrdoButton.small(
                      label: l10n.receiptFromCatalog,
                      expand: true,
                      onPressed: onPickModel,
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

/// Список под камерой: вопрос или ошибка сверху, принятое — новое первым.
class ReceiptList extends StatelessWidget {
  const new({
    required this.state,
    required this.question,
    required this.onDismissError,
    required this.onRemove,
    required this.onQty,
    super.key,
  });

  final ReceiptState state;
  final Widget? question;
  final VoidCallback onDismissError;
  final ValueChanged<int> onRemove;
  final void Function(int index, int qty) onQty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = state.lines;
    final error = switch (state.prompt) {
      final ErrorPrompt e => e,
      _ => null,
    };
    if (question == null && error == null && lines.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xl),
        child: Text(
          l10n.receiptEmptyHint,
          textAlign: TextAlign.center,
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
        ),
      );
    }
    return CustomScrollView(
      slivers: [
        if (question case final card?)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
              child: card,
            ),
          ),
        if (error != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
              child: OrdoGroup(
                children: [
                  ReceiptErrorRow(error: error, onDismiss: onDismissError),
                ],
              ),
            ),
          ),
        // Партия бывает на сотни коробок: строим только видимое.
        SliverList.builder(
          itemCount: lines.length,
          itemBuilder: (context, i) {
            final index = lines.length - 1 - i;
            return OrdoGroupItem(
              key: ObjectKey(lines[index]),
              index: i,
              count: lines.length,
              child: ReceiptScannedRow(
                line: lines[index],
                onRemove: () => onRemove(index),
                onQty: (qty) => onQty(index, qty),
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: OrdoSpacing.md)),
      ],
    );
  }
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
      ReceiptError.manyPhones => l10n.receiptErrorManyPhones,
    };

/// Строка ошибки над списком: «Уже на складе». Скан не останавливается:
/// продавец видит её и наводит на следующую коробку.
class ReceiptErrorRow extends StatelessWidget {
  const new({required this.error, required this.onDismiss, super.key});

  final ErrorPrompt error;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        onTap: onDismiss,
        chevron: false,
      ),
    );
  }
}

/// Принятая штука. Убрать — свайпом влево, количество — тут же.
class ReceiptScannedRow extends StatelessWidget {
  const new({
    required this.line,
    required this.onRemove,
    required this.onQty,
    super.key,
  });

  final ReceiptLine line;
  final VoidCallback onRemove;
  final ValueChanged<int> onQty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imei = line.imei1;
    return Dismissible(
      key: ObjectKey(line),
      direction: DismissDirection.endToStart,
      dismissThresholds: const {DismissDirection.endToStart: 0.3},
      background: Container(
        color: OrdoColors.danger,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
        child: Text(
          l10n.receiptRemove,
          style: OrdoTypography.label.copyWith(color: OrdoColors.onGraphite),
        ),
      ),
      onDismissed: (_) => onRemove(),
      child: OrdoRow(
        leading: VariantArt(line.variant),
        title: line.variant.title,
        subtitle: imei == null
            ? line.variant.salePrice.format()
            : line.imei2 == null
            ? l10n.receiptImei(imei.display)
            : l10n.receiptImeiTwoSim(imei.display),
        trailing: imei == null
            ? OrdoStepper(
                value: line.qty,
                lessLabel: l10n.cashierLess,
                moreLabel: l10n.cashierMore,
                compact: true,
                onChanged: onQty,
              )
            : IconButton(
                tooltip: l10n.receiptRemove,
                onPressed: onRemove,
                icon: const Icon(
                  OrdoIcons.close,
                  size: 18,
                  color: OrdoColors.muted,
                ),
              ),
      ),
    );
  }
}
