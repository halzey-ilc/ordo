part of 'shift_widgets.dart';

// Шторка расхода из смены.

class _ExpenseSheet extends StatefulWidget {
  const new();

  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  ExpenseCategory _category = ExpenseCategory.taxi;
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = parseSom(_amount.text);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.expenseTitle, style: OrdoTypography.title),
          const SizedBox(height: OrdoSpacing.md),
          Wrap(
            spacing: OrdoSpacing.xs,
            runSpacing: OrdoSpacing.xs,
            children: [
              for (final c in ExpenseCategory.values)
                OrdoChip(
                  label: expenseLabel(l10n, c),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoTextField(
            label: l10n.debtPayAmount,
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoTextField(label: l10n.expenseNote, controller: _note),
          const SizedBox(height: OrdoSpacing.sm),
          Text(
            l10n.expenseFromTill,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.commonSave,
            onPressed: amount == null || !amount.isPositive
                ? null
                : () =>
                      Navigator.of(context)
                          .pop((_category, amount, _note.text)),
          ),
        ],
      ),
    );
  }
}
