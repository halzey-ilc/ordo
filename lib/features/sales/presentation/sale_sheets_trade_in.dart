part of 'sale_sheets.dart';

// Шторка приёма телефона в trade-in.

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
          leading: const Icon(OrdoIcons.smartphone),
          title: Text(
            model?.title ?? l10n.tradeInPickModel,
            style: OrdoTypography.label,
          ),
          trailing: const Icon(OrdoIcons.chevronRight),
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
