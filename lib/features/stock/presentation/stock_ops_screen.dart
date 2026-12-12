import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/stock_ops_view_model.dart';
import 'package:ordo/features/stock/presentation/stock_ops_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Приёмка»: товар, который другая точка уже отправила сюда.
class IncomingScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final incoming = ref.watch(incomingTransfersProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.opsIncomingTitle)),
      body: incoming == null
          ? null
          : incoming.isEmpty
          ? Center(
              child: OrdoEmptyState(
                icon: OrdoIcons.check,
                title: l10n.opsIncomingEmpty,
                message: l10n.opsIncomingEmptyHint,
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
              children: [
                OrdoGroup(
                  children: [
                    for (final transfer in incoming)
                      _IncomingRow(
                        key: ValueKey(transfer.id),
                        transfer: transfer,
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Перемещение в пути: откуда, сколько, «Принять».
class _IncomingRow extends ConsumerStatefulWidget {
  const new({required this.transfer, super.key});

  final IncomingTransfer transfer;

  @override
  ConsumerState<_IncomingRow> createState() => _IncomingRowState();
}

class _IncomingRowState extends ConsumerState<_IncomingRow> {
  var _busy = false;

  Future<void> _receive() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await ref
        .read(stockOpsRepositoryProvider)
        .receiveTransfer(widget.transfer);
    if (!mounted) return;
    setState(() => _busy = false);
    opsToast(context, switch (result) {
      Ok() => l10n.opsReceived,
      Err(:final failure) => opsFailureText(l10n, failure),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = widget.transfer;
    return OrdoRow(
      leading: const OrdoIconTile(
        OrdoIcons.moveToInboxOutlined,
        color: OrdoColors.warning,
      ),
      title: l10n.opsIncomingFrom(t.fromName, t.toName),
      subtitle: l10n.opsItems(t.count),
      trailing: OrdoButton.small(
        label: l10n.opsReceive,
        onPressed: _busy ? null : _receive,
      ),
    );
  }
}
