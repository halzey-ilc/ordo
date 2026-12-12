import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Счёт собеседнику: за что и сколько. `null` — передумали.
Future<ChatItem?> showInvoiceSheet(BuildContext context) =>
    showOrdoSheet<ChatItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => const _InvoiceSheet(),
    );

class _InvoiceSheet extends StatefulWidget {
  const new();

  @override
  State<_InvoiceSheet> createState() => _InvoiceSheetState();
}

class _InvoiceSheetState extends State<_InvoiceSheet> {
  final _title = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _title.text.trim();
    final amount = int.tryParse(_amount.text) ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OrdoSpacing.screen,
        OrdoSpacing.lg,
        OrdoSpacing.screen,
        OrdoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.chatInvoiceLabel,
            textAlign: TextAlign.center,
            style: OrdoTypography.head,
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoTextField(
            label: l10n.chatInvoiceTitle,
            hint: l10n.chatInvoiceTitleHint,
            controller: _title,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoTextField(
            label: l10n.chatInvoiceAmount,
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.chatInvoiceSend,
            onPressed: title.isEmpty || amount == 0
                ? null
                : () => Navigator.of(context).pop(
                    ChatItem(
                      title: title,
                      price: Money.major(amount, Currency.kgs),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
