import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/fines/data/fine_providers.dart';
import 'package:ordo/features/fines/domain/fine.dart';
import 'package:ordo/features/fines/presentation/fine_sheet.dart';
import 'package:ordo/features/fines/presentation/fines_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Штрафы месяца: руководитель видит всех и назначает, продавец — свои,
/// с причиной и комментарием.
class FinesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final manager = ref.watch(isManagerProvider).value ?? false;
    final fines = ref.watch(monthFinesProvider).value ?? const <Fine>[];
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(
          manager ? l10n.finesTitle : l10n.finesMine,
          style: OrdoTypography.title,
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: OrdoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.finesMonth,
                      style: OrdoTypography.subhead.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                    OrdoAmount(Fine.total(fines)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: fines.isEmpty
                  ? OrdoEmptyState(
                      icon: OrdoIcons.verifiedUserOutlined,
                      title: l10n.finesNone,
                    )
                  : OrdoLazyList(
                      padding: const EdgeInsets.all(OrdoSpacing.lg),
                      itemCount: fines.length,
                      itemBuilder: (context, i) =>
                          _FineCard(fine: fines[i], canCancel: manager),
                    ),
            ),
            if (manager)
              Padding(
                padding: const EdgeInsets.all(OrdoSpacing.lg),
                child: OrdoButton(
                  label: l10n.finesAdd,
                  onPressed: () => showFineSheet(context, ref),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FineCard extends ConsumerWidget {
  const new({required this.fine, required this.canCancel});

  final Fine fine;
  final bool canCancel;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.finesCancelAsk),
        content: Text(l10n.finesCancelText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.finesKeepFine),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.finesCancel),
          ),
        ],
      ),
    );
    if (sure ?? false) await ref.read(fineRepositoryProvider).cancel(fine.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context)
        .formatShortDate(fine.createdAt.toLocal());
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
      child: OrdoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    fineReasonLabel(l10n, fine.reason),
                    style: OrdoTypography.head,
                  ),
                ),
                Text(
                  fine.amount.format(),
                  style: OrdoTypography.head.copyWith(
                    color: fine.isCancelled
                        ? OrdoColors.muted
                        : OrdoColors.danger,
                    decoration: fine.isCancelled
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ],
            ),
            Text([?fine.memberName, date].join(' · '), style: muted),
            if (fine.note case final note?)
              Padding(
                padding: const EdgeInsets.only(top: OrdoSpacing.xs),
                child: Text(note, style: OrdoTypography.subhead),
              ),
            if (fine.isCancelled)
              Text(l10n.finesCancelled, style: muted)
            else if (canCancel)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _cancel(context, ref),
                  child: Text(l10n.finesCancel),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
