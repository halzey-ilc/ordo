import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/receipt_summary.dart';
import 'package:ordo/features/stock/presentation/receipt_widgets.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// F-05. «Проверьте приход»: модели одной строкой, сверху те, где нужна
/// закупочная цена, внизу итог и «Принять N шт».
class ReceiptReview extends ConsumerWidget {
  const new({
    required this.onBack,
    required this.onPost,
    required this.supplier,
    required this.invoice,
    super.key,
  });

  /// От кого и по какой накладной: попадёт в историю каждого телефона.
  final TextEditingController supplier;
  final TextEditingController invoice;

  final VoidCallback onBack;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(receiptViewModelProvider);
    final seesCosts = ref.watch(seesCostsProvider).value ?? false;
    final location = ref.watch(currentLocationProvider);
    final summary = ReceiptSummary.of(
      state.lines,
      checkCosts: seesCosts,
      currency: state.currency,
    );
    final groups = summary.ready.length + summary.needsCost.length;

    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.screen,
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onBack,
                      icon: const Icon(OrdoIcons.chevronLeft),
                      label: Text(l10n.receiptBackToScanner),
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.sm),
                  Text(l10n.receiptReviewTitle, style: OrdoTypography.title1),
                  const SizedBox(height: OrdoSpacing.xs + 2),
                  Text(
                    [
                      if (location != null) location.name,
                      l10n.receiptReviewLines(groups),
                    ].join(' · '),
                    style: OrdoTypography.subhead.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.md),
                  if (seesCosts) const ReceiptCurrencyRow(),
                  if (summary.needsCost.isNotEmpty) ...[
                    _Header(
                      l10n.receiptReviewNeedsLook(summary.needsCost.length),
                    ),
                    OrdoGroup(
                      margin: EdgeInsets.zero,
                      children: [
                        for (final group in summary.needsCost)
                          _CostRow(
                            key: ValueKey(group.variant.variantId),
                            group: group,
                          ),
                      ],
                    ),
                  ],
                  if (summary.ready.isNotEmpty) ...[
                    _Header(l10n.receiptReviewAllGood(summary.ready.length)),
                    OrdoGroup(
                      margin: EdgeInsets.zero,
                      children: [
                        for (final group in summary.ready)
                          OrdoRow(
                            title: group.variant.title,
                            subtitle: switch (group.unitCost) {
                              final cost? when seesCosts =>
                                l10n.receiptReviewQtyAt(
                                  group.qty,
                                  cost.format(),
                                ),
                              _ => l10n.receiptQty(group.qty),
                            },
                            trailing: seesCosts && group.total != null
                                ? Text(
                                    group.total!.format(),
                                    style: OrdoTypography.head,
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: OrdoSpacing.md),
                  _Supplier(supplier: supplier, invoice: invoice),
                  const SizedBox(height: OrdoSpacing.lg),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.screen,
                OrdoSpacing.sm,
                OrdoSpacing.screen,
                OrdoSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (seesCosts)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: OrdoSpacing.md - 2,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.receiptReviewTotal,
                              style: OrdoTypography.subhead.copyWith(
                                color: OrdoColors.muted,
                              ),
                            ),
                          ),
                          Text(
                            summary.total.format(),
                            style: OrdoTypography.title2,
                          ),
                        ],
                      ),
                    ),
                  OrdoButton(
                    label: l10n.receiptAccept(summary.units),
                    loading: state.isPosting,
                    onPressed: state.lines.isEmpty || !state.hasRate
                        ? null
                        : onPost,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      OrdoSpacing.lg,
      OrdoSpacing.xlg,
      OrdoSpacing.lg,
      OrdoSpacing.sm,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
      ),
    ),
  );
}

/// От кого товар: нужно не каждому приходу, поэтому свёрнуто.
class _Supplier extends StatefulWidget {
  const new({required this.supplier, required this.invoice});

  final TextEditingController supplier;
  final TextEditingController invoice;

  @override
  State<_Supplier> createState() => _SupplierState();
}

class _SupplierState extends State<_Supplier> {
  late bool _open =
      widget.supplier.text.isNotEmpty || widget.invoice.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoGroup(
      margin: EdgeInsets.zero,
      children: [
        if (!_open)
          OrdoRow(
            title: l10n.receiptReviewDetails,
            onTap: () => setState(() => _open = true),
          )
        else ...[
          OrdoFieldRow(
            label: l10n.receiptSupplier,
            hint: l10n.receiptSupplierHint,
            controller: widget.supplier,
          ),
          OrdoFieldRow(
            label: l10n.receiptInvoice,
            controller: widget.invoice,
            textInputAction: TextInputAction.done,
          ),
        ],
      ],
    );
  }
}

/// Модель без закупочной цены: цена вводится прямо в строке и сразу
/// ложится на все штуки модели.
class _CostRow extends ConsumerStatefulWidget {
  const new({required this.group, super.key});

  final ReceiptGroup group;

  @override
  ConsumerState<_CostRow> createState() => _CostRowState();
}

class _CostRowState extends ConsumerState<_CostRow> {
  final _cost = TextEditingController();

  @override
  void dispose() {
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(
      receiptViewModelProvider.select((s) => s.currency),
    );
    final group = widget.group;
    return OrdoRow(
      leading: const OrdoIconTile(
        OrdoIcons.priorityHigh,
        color: OrdoColors.warning,
      ),
      title: group.variant.title,
      subtitle: l10n.receiptReviewNoCost(group.qty),
      below: Padding(
        padding: const EdgeInsets.only(top: OrdoSpacing.sm),
        // Ушли из поля без «Готово» — цену тоже не теряем.
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (!focused) _apply(_cost.text, currency);
          },
          child: OrdoTextField(
            label: l10n.receiptCostIn(currency.symbol),
            controller: _cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            textInputAction: TextInputAction.done,
            // Цена применяется по «Готово», а не на каждую цифру: иначе
            // строка перепрыгнула бы в «Всё верно» после первой цифры.
            onSubmitted: (value) => _apply(value, currency),
          ),
        ),
      ),
    );
  }

  void _apply(String value, Currency currency) {
    final cost = parseAmount(value, currency);
    if (cost == null || cost.amountMinor <= 0) return;
    ref
        .read(receiptViewModelProvider.notifier)
        .setModelCost(widget.group.variant.variantId, cost);
  }
}
