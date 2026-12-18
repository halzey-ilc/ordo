part of 'sale_sheets.dart';

// Покупатель чека, отложенные чеки и скидка на весь чек.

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
            leading: const Icon(OrdoIcons.receiptLongOutlined),
            title: Text(
              cart.lines.map((l) => l.variant.title).join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrdoTypography.label,
            ),
            subtitle: Text(
              [
                time.formatTimeOfDay(TimeOfDay.fromDateTime(cart.heldAt)),
                ?cart.customer?.name,
                if (cart.until case final until?)
                  l10n.cashierHeldUntil(
                    time.formatTimeOfDay(TimeOfDay.fromDateTime(until)),
                  ),
              ].join(' · '),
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
            leading: const Icon(OrdoIcons.personOutline),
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

/// Скидка процентом на весь чек: «−10 % на всё» одним нажатием.
Future<void> showCartDiscountSheet(BuildContext context) =>
    _sheet(context, (_) => const _CartDiscountSheet());

class _CartDiscountSheet extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_CartDiscountSheet> createState() => _CartDiscountSheetState();
}

class _CartDiscountSheetState extends ConsumerState<_CartDiscountSheet> {
  final _percent = TextEditingController();

  @override
  void dispose() {
    _percent.dispose();
    super.dispose();
  }

  void _apply(int percent) {
    final canGoBelow = ref.read(canDiscountBelowMinProvider).value ?? false;
    final clamped = ref
        .read(cashierViewModelProvider.notifier)
        .discountAll(percent, canGoBelowMin: canGoBelow);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).pop();
    if (clamped) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.cashierDiscountClamped)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Право продавать ниже минимума нужно к моменту нажатия.
    ref.watch(canDiscountBelowMinProvider);
    final percent = int.tryParse(_percent.text.trim());
    final valid = percent != null && percent >= 0 && percent <= 100;
    return _SheetBody(
      title: l10n.cashierCartDiscount,
      children: [
        Wrap(
          spacing: OrdoSpacing.sm,
          runSpacing: OrdoSpacing.sm,
          children: [
            for (final p in const [3, 5, 10, 15, 20])
              ActionChip(label: Text('$p %'), onPressed: () => _apply(p)),
          ],
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoTextField(
          label: l10n.cashierPercentLabel,
          controller: _percent,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: l10n.commonSave,
          onPressed: valid ? () => _apply(percent) : null,
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoButton.secondary(
          label: l10n.cashierClearDiscount,
          onPressed: () => _apply(0),
        ),
      ],
    );
  }
}
