import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/count_screen.dart';
import 'package:ordo/features/stock/presentation/move_screen.dart';
import 'package:ordo/features/stock/presentation/stock_ops_view_model.dart';
import 'package:ordo/features/stock/presentation/stock_ops_widgets.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Склад»: сверху то, что ждёт приёмки, ниже перемещение, списание и
/// ревизия. Списание и ревизия — только владельцу и администратору.
class StockOpsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final incoming = ref.watch(incomingTransfersProvider).value ?? const [];
    final manager = ref.watch(isManagerProvider).value ?? false;
    final location = ref.watch(currentLocationProvider);
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return OpsPage(
      title: l10n.opsTitle,
      subtitle: location?.name,
      children: [
        if (incoming.isNotEmpty) ...[
          OpsSection(l10n.opsIncomingCount(incoming.length)),
          OpsBox(
            child: OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                for (final transfer in incoming)
                  _IncomingRow(transfer: transfer),
              ],
            ),
          ),
        ],
        OpsSection(l10n.opsActions),
        OpsBox(
          child: OrdoGroup(
            margin: EdgeInsets.zero,
            children: [
              OrdoRow(
                leading: const OrdoIconTile(Icons.local_shipping_outlined),
                title: l10n.opsTransfer,
                subtitle: l10n.opsTransferHint,
                onTap: () => open(const MoveScreen(writeOff: false)),
              ),
              if (manager) ...[
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.delete_outline,
                    color: OrdoColors.danger,
                  ),
                  title: l10n.opsWriteOff,
                  subtitle: l10n.opsWriteOffHint,
                  onTap: () => open(const MoveScreen(writeOff: true)),
                ),
                OrdoRow(
                  leading: const OrdoIconTile(
                    Icons.fact_check_outlined,
                    color: OrdoColors.success,
                  ),
                  title: l10n.opsCount,
                  subtitle: l10n.opsCountHint,
                  onTap: () => open(const CountScreen()),
                ),
              ],
            ],
          ),
        ),
        if (!manager)
          OpsBox(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.lg,
                0,
              ),
              child: Text(
                l10n.opsOnlyManagers,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Перемещение в пути: откуда, сколько, «Принять».
class _IncomingRow extends ConsumerStatefulWidget {
  const new({required this.transfer});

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
        Icons.move_to_inbox_outlined,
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
