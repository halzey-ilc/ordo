import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sync/data/backend_providers.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что за операция отвергнута, по-человечески. Документ узнаём по виду
/// из очереди, прямую запись — по таблице.
String rejectionLabel(AppLocalizations l10n, String table, String? data) {
  if (table != documentOutboxTable) return l10n.rejectedOther;
  final kind = switch (data) {
    final text? => (jsonDecode(text) as Map<String, Object?>?)?['kind'],
    null => null,
  };
  return switch (kind) {
    'sale' => l10n.rejectedSale,
    'refund' => l10n.rejectedRefund,
    'exchange' => l10n.rejectedExchange,
    'debt_payment' => l10n.rejectedDebt,
    'shift_open' || 'shift_close' || 'expense' => l10n.rejectedShift,
    'receipt' ||
    'transfer' ||
    'transfer_receive' ||
    'write_off' ||
    'inventory' => l10n.rejectedStock,
    _ => l10n.rejectedOther,
  };
}

/// Список отвергнутых сервером операций. «Понятно» убирает их с экрана:
/// на сервер они всё равно не уйдут, а повторять их надо осознанно.
Future<void> showRejections(BuildContext context, WidgetRef ref) async {
  final db = ref.read(powerSyncDatabaseProvider);
  final rows = await db.getAll(
    'SELECT table_name, data, error_message, created_at '
    'FROM $uploadRejectionsTable ORDER BY created_at DESC LIMIT 50',
  );
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final local = MaterialLocalizations.of(context);
  final clear = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: OrdoColors.background,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.rejectedTitle, style: OrdoTypography.title),
          const SizedBox(height: OrdoSpacing.xs),
          Text(
            l10n.rejectedBody,
            style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.md),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final row in rows)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      rejectionLabel(
                        l10n,
                        row['table_name']! as String,
                        row['data'] as String?,
                      ),
                      style: OrdoTypography.label,
                    ),
                    subtitle: Text(
                      [
                        if (DateTime.tryParse(
                              row['created_at'] as String? ?? '',
                            )
                            case final at?)
                          local.formatShortDate(at.toLocal()),
                        ?row['error_message'] as String?,
                      ].join(' · '),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoButton(
            label: l10n.rejectedClear,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    ),
  );
  if (clear ?? false) {
    await db.execute('DELETE FROM $uploadRejectionsTable');
  }
}
