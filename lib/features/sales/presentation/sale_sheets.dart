import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/data/sale_providers.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(OrdoRadii.xl)),
);

Future<T?> _sheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: _sheetShape,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: builder(context),
      ),
    );

class _SheetBody extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(OrdoSpacing.screen),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: OrdoTypography.title),
        const SizedBox(height: OrdoSpacing.md),
        ...children,
      ],
    ),
  );
}

/// Выбор конкретного телефона модели по IMEI.
Future<UnitOnHand?> showUnitPicker(
  BuildContext context,
  StockVariant variant,
  List<UnitOnHand> units,
) => _sheet(
  context,
  (context) => _SheetBody(
    title: variant.title,
    children: [
      for (final unit in units)
        ListTile(
          leading: const Icon(Icons.smartphone),
          title: Text(switch (unit.imei) {
            final v? => Imei.parse(v).valueOrNull?.display ?? v,
            null => '—',
          }, style: OrdoTypography.label),
          onTap: () => Navigator.of(context).pop(unit),
        ),
    ],
  ),
);

/// Камера кассы. [onCode] возвращает `true`, если товар добавлен: тогда
/// камера остаётся открытой для следующего товара.
Future<void> showScannerSheet(
  BuildContext context, {
  required Future<bool> Function(String code) onCode,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: OrdoColors.graphite,
  shape: _sheetShape,
  builder: (context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.6,
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(OrdoRadii.xl),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CodeScanner(onCode: onCode),
          Positioned(
            top: OrdoSpacing.sm,
            left: OrdoSpacing.sm,
            child: OcrImeiButton(
              dark: true,
              onImeis: (found) async {
                await onCode(found.first.value);
              },
            ),
          ),
          Positioned(
            top: OrdoSpacing.sm,
            right: OrdoSpacing.sm,
            child: IconButton(
              tooltip: AppLocalizations.of(context).commonClose,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: OrdoColors.onGraphite),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// Количество и цена строки чека.
Future<void> showLineEditor(BuildContext context, int index) =>
    _sheet(context, (_) => _LineEditor(index: index));

class _LineEditor extends ConsumerStatefulWidget {
  const new({required this.index});

  final int index;

  @override
  ConsumerState<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends ConsumerState<_LineEditor> {
  late final CartLine _line = ref
      .read(cashierViewModelProvider)
      .lines[widget.index];
  late int _qty = _line.qty;
  late final _price = TextEditingController(
    text: '${_line.total.amountMinor ~/ _line.qty ~/ 100}',
  );

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final price = parseSom(_price.text);
    final canGoBelow = ref.watch(canDiscountBelowMinProvider).value ?? false;
    final belowMin = price != null && price < _line.variant.minPrice;
    return _SheetBody(
      title: _line.variant.title,
      children: [
        if (_line.unitId == null) ...[
          Row(
            children: [
              Expanded(
                child: Text(l10n.cashierQtyLabel, style: OrdoTypography.body),
              ),
              IconButton.outlined(
                tooltip: l10n.cashierLess,
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  '$_qty',
                  textAlign: TextAlign.center,
                  style: OrdoTypography.title,
                ),
              ),
              IconButton.outlined(
                tooltip: l10n.cashierMore,
                onPressed: () => setState(() => _qty++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
        ],
        OrdoTextField(
          label: l10n.cashierPriceLabel,
          controller: _price,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
          errorText: belowMin
              ? (canGoBelow
                    ? l10n.cashierBelowMinOwner(_line.variant.minPrice.format())
                    : l10n.cashierBelowMinSeller(
                        _line.variant.minPrice.format(),
                      ))
              : null,
        ),
        const SizedBox(height: OrdoSpacing.xs),
        Text(
          l10n.cashierRetail(_line.variant.salePrice.format()),
          style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: l10n.commonSave,
          onPressed: price == null || (belowMin && !canGoBelow)
              ? null
              : () {
                  ref.read(cashierViewModelProvider.notifier)
                    ..setQty(widget.index, _qty)
                    ..setLineTotal(widget.index, price.times(_qty));
                  Navigator.of(context).pop();
                },
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoButton.secondary(
          label: l10n.cashierRemove,
          onPressed: () {
            ref
                .read(cashierViewModelProvider.notifier)
                .removeLine(widget.index);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

/// Приём телефона в trade-in: модель, IMEI, батарея, оценка.
Future<TradeIn?> showTradeInSheet(BuildContext context, TradeIn? current) =>
    _sheet(context, (_) => _TradeInSheet(current: current));

class _TradeInSheet extends StatefulWidget {
  const new({required this.current});

  final TradeIn? current;

  @override
  State<_TradeInSheet> createState() => _TradeInSheetState();
}

class _TradeInSheetState extends State<_TradeInSheet> {
  late StockVariant? _model = widget.current?.variant;
  late final _imei = TextEditingController(
    text: widget.current?.imei?.value ?? '',
  );
  late final _battery = TextEditingController(
    text: widget.current?.batteryPct?.toString() ?? '',
  );
  late final _valuation = TextEditingController(
    text: switch (widget.current?.valuation) {
      final m? => '${m.amountMinor ~/ 100}',
      null => '',
    },
  );

  @override
  void dispose() {
    _imei.dispose();
    _battery.dispose();
    _valuation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imeiText = _imei.text.trim();
    final imei = imeiText.isEmpty ? null : Imei.parse(imeiText).valueOrNull;
    final imeiBad = imeiText.isNotEmpty && imei == null;
    final battery = int.tryParse(_battery.text);
    final batteryBad = battery != null && (battery < 0 || battery > 100);
    final valuation = parseSom(_valuation.text);
    final model = _model;
    final ready =
        model != null &&
        valuation != null &&
        valuation.isPositive &&
        !imeiBad &&
        !batteryBad;
    return _SheetBody(
      title: l10n.tradeInTitle,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.smartphone),
          title: Text(
            model?.title ?? l10n.tradeInPickModel,
            style: OrdoTypography.label,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final picked = await showVariantPicker(context, serial: true);
            if (picked != null) setState(() => _model = picked);
          },
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoTextField(
          label: l10n.tradeInImei,
          controller: _imei,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: imeiBad ? l10n.tradeInImeiBad : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoTextField(
          label: l10n.tradeInBattery,
          controller: _battery,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: batteryBad ? l10n.tradeInBatteryBad : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoTextField(
          label: l10n.tradeInValuation,
          controller: _valuation,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: l10n.tradeInAccept,
          onPressed: ready
              ? () => Navigator.of(context).pop(
                  TradeIn(
                    variant: model,
                    valuation: valuation,
                    imei: imei,
                    batteryPct: battery,
                  ),
                )
              : null,
        ),
      ],
    );
  }
}

/// Отложенные чеки: возвращает индекс выбранного.
Future<int?> showHeldCarts(BuildContext context) =>
    _sheet(context, (_) => const _HeldCarts());

class _HeldCarts extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final held = ref.watch(cashierViewModelProvider).held;
    final time = MaterialLocalizations.of(context);
    return _SheetBody(
      title: l10n.cashierHeld,
      children: [
        for (final (i, cart) in held.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(
              cart.lines.map((l) => l.variant.title).join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrdoTypography.label,
            ),
            subtitle: Text(
              time.formatTimeOfDay(TimeOfDay.fromDateTime(cart.heldAt)),
              style: OrdoTypography.caption,
            ),
            trailing: Text(
              cart.total.format(),
              style: OrdoTypography.amountSmall,
            ),
            onTap: () => Navigator.of(context).pop(i),
          ),
      ],
    );
  }
}

/// Покупатель: поиск среди знакомых или новый.
Future<Customer?> showCustomerSheet(BuildContext context, Customer? current) =>
    _sheet(context, (_) => _CustomerSheet(current: current));

class _CustomerSheet extends ConsumerStatefulWidget {
  const new({required this.current});

  final Customer? current;

  @override
  ConsumerState<_CustomerSheet> createState() => _CustomerSheetState();
}

class _CustomerSheetState extends ConsumerState<_CustomerSheet> {
  late final _name = TextEditingController(text: widget.current?.name ?? '');
  late final _phone = TextEditingController(text: widget.current?.phone ?? '');
  List<Customer> _found = const [];

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final found = query.trim().length < 2
        ? const <Customer>[]
        : await ref.read(saleRepositoryProvider).searchCustomers(query);
    if (mounted) setState(() => _found = found);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    return _SheetBody(
      title: l10n.customerTitle,
      children: [
        OrdoTextField(
          label: l10n.customerName,
          controller: _name,
          textInputAction: TextInputAction.next,
          onChanged: _search,
          autofocus: widget.current == null,
        ),
        for (final c in _found)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(c.name, style: OrdoTypography.label),
            subtitle: c.phone == null ? null : Text(c.phone!),
            onTap: () => Navigator.of(context).pop(c),
          ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoTextField(
          label: l10n.customerPhone,
          hint: '0555 123 456',
          controller: _phone,
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: l10n.commonSave,
          onPressed: name.isEmpty
              ? null
              : () => Navigator.of(context).pop(
                  Customer(
                    name: name,
                    phone: _phone.text.trim().isEmpty
                        ? null
                        : _phone.text.trim(),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Сумма к оплате долга.
Future<(PaymentMethod, Money)?> showDebtPaymentSheet(
  BuildContext context,
  DebtSummary debt,
) => _sheet(context, (_) => _DebtPaymentSheet(debt: debt));

class _DebtPaymentSheet extends StatefulWidget {
  const new({required this.debt});

  final DebtSummary debt;

  @override
  State<_DebtPaymentSheet> createState() => _DebtPaymentSheetState();
}

class _DebtPaymentSheetState extends State<_DebtPaymentSheet> {
  late final _amount = TextEditingController(
    text: '${(widget.debt.nextAmount ?? widget.debt.rest).amountMinor ~/ 100}',
  );
  PaymentMethod _method = PaymentMethod.cash;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = parseSom(_amount.text);
    final tooMuch = amount != null && amount > widget.debt.rest;
    return _SheetBody(
      title: l10n.debtPayTitle(widget.debt.customerName),
      children: [
        Text(
          l10n.debtRestOf(
            widget.debt.rest.format(),
            widget.debt.principal.format(),
          ),
          style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoTextField(
          label: l10n.debtPayAmount,
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: tooMuch ? l10n.debtPayTooMuch : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.md),
        Wrap(
          spacing: OrdoSpacing.xs,
          runSpacing: OrdoSpacing.xs,
          children: [
            for (final method in PaymentMethod.values)
              if (method != PaymentMethod.debt)
                OrdoChip(
                  label: switch (method) {
                    PaymentMethod.cash => l10n.payCash,
                    PaymentMethod.mbank => l10n.payMbank,
                    PaymentMethod.odengi => l10n.payOdengi,
                    PaymentMethod.card => l10n.payCard,
                    PaymentMethod.debt => l10n.payDebt,
                  },
                  selected: _method == method,
                  onSelected: (_) => setState(() => _method = method),
                ),
          ],
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: l10n.debtPayAccept,
          onPressed: amount == null || !amount.isPositive || tooMuch
              ? null
              : () => Navigator.of(context).pop((_method, amount)),
        ),
      ],
    );
  }
}
