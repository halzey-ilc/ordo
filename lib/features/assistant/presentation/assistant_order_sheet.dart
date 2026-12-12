import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Собранный заказ: количество правится, текст уходит поставщику туда, где
/// с ним и так переписываются.
Future<void> showAssistantOrder(BuildContext context, List<OrderLine> lines) =>
    showOrdoSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => _OrderSheet(lines: lines),
    );

class _OrderSheet extends StatefulWidget {
  const new({required this.lines});

  final List<OrderLine> lines;

  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  late final List<int> _qty = [for (final l in widget.lines) l.qty];

  void _send(AppLocalizations l10n) {
    final text = [
      l10n.aiOrderHello,
      for (final (i, l) in widget.lines.indexed)
        // Ноль — человек вычеркнул позицию.
        if (_qty[i] > 0) '${l.name} — ${l10n.reportsQty(_qty[i])}',
      l10n.aiOrderAsk,
    ].join('\n');
    unawaited(SharePlus.instance.share(ShareParams(text: text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.xlg,
              OrdoSpacing.xlg,
              OrdoSpacing.xlg,
              OrdoSpacing.md,
            ),
            child: Text(l10n.aiOrderTitle, style: OrdoTypography.title1),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: OrdoGroup(
                children: [
                  for (final (i, line) in widget.lines.indexed)
                    OrdoRow(
                      title: line.name,
                      subtitle: l10n.aiOrderLeft(line.daysLeft),
                      trailing: OrdoStepper(
                        value: _qty[i],
                        min: 0,
                        lessLabel: l10n.aiOrderLess,
                        moreLabel: l10n.aiOrderMore,
                        onChanged: (v) => setState(() => _qty[i] = v),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.lg),
            child: OrdoButton(
              label: l10n.aiOrderSend,
              onPressed: _qty.every((q) => q == 0) ? null : () => _send(l10n),
            ),
          ),
        ],
      ),
    );
  }
}
