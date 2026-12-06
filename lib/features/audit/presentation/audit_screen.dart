import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/audit/data/audit_providers.dart';
import 'package:ordo/features/audit/data/audit_repository.dart';
import 'package:ordo/features/audit/domain/audit.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что за запись, по-человечески.
String auditEntityLabel(AppLocalizations l10n, String entity) =>
    switch (entity) {
      'sales' => l10n.auditSale,
      'sale_lines' => l10n.auditSaleLine,
      'payments' => l10n.auditPayment,
      'refunds' => l10n.auditRefund,
      'trade_ins' => l10n.auditTradeIn,
      'serial_units' => l10n.auditUnit,
      'serial_unit_costs' || 'variant_costs' => l10n.auditCost,
      'product_variants' => l10n.auditProduct,
      'memberships' || 'membership_locations' => l10n.auditMember,
      'shifts' => l10n.auditShift,
      'debts' || 'debt_payments' => l10n.auditDebt,
      'expenses' => l10n.auditExpense,
      'receipts' => l10n.auditReceipt,
      'transfers' => l10n.auditTransfer,
      'write_offs' => l10n.auditWriteOff,
      'inventories' => l10n.auditInventory,
      'fx_rates' => l10n.auditRate,
      _ => entity,
    };

/// Значение поля: суммы в тыйынах — деньгами, остальное как есть.
String auditValue(String field, Object? value) {
  if (value == null) return '—';
  if (field.endsWith('_minor') && value is num) {
    return Money(value.toInt(), Currency.kgs).format();
  }
  final text = '$value';
  return text.length > 40 ? '${text.substring(0, 40)}…' : text;
}

/// Строка «поле: было → стало»; у новой и удалённой записи — одно значение.
String auditChange(
  String action,
  String field,
  ({Object? before, Object? after}) change,
) {
  if (action != 'update') {
    return '$field: ${auditValue(field, change.after ?? change.before)}';
  }
  final before = auditValue(field, change.before);
  return '$field: $before → ${auditValue(field, change.after)}';
}

/// Журнал действий организации: продажи, цены, смены, доступы.
class AuditScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends ConsumerState<AuditScreen> {
  final _entries = <AuditEntry>[];
  AuditFailure? _failure;
  bool _loading = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load({bool reset = false}) async {
    final orgId = ref.read(currentLocationProvider)?.orgId;
    if (orgId == null || _loading || (_done && !reset)) return;
    setState(() {
      _loading = true;
      if (reset) {
        _entries.clear();
        _done = false;
        _failure = null;
      }
    });
    final result = await ref
        .read(auditRepositoryProvider)
        .page(orgId, before: _entries.lastOrNull?.at);
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (result) {
        case Ok(:final value):
          _entries.addAll(value);
          _done = value.length < AuditRepository.pageSize;
          _failure = null;
        case Err(:final failure):
          _failure = failure;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.auditTitle, style: OrdoTypography.title),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: OrdoLazyList(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          itemCount: _entries.length,
          itemBuilder: (context, i) {
            // Подгружаем следующую страницу заранее, за 10 строк до конца.
            if (i >= _entries.length - 10) unawaited(_load());
            return _EntryTile(entry: _entries[i]);
          },
          footer: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(OrdoSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_failure != null)
              Padding(
                padding: const EdgeInsets.all(OrdoSpacing.lg),
                child: Column(
                  children: [
                    Text(
                      switch (_failure!) {
                        AuditOffline() => l10n.auditOffline,
                        AuditNotAllowed() => l10n.auditNotAllowed,
                      },
                      textAlign: TextAlign.center,
                      style: OrdoTypography.body.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _load(reset: _entries.isEmpty),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              )
            else if (_entries.isEmpty && _done)
              Padding(
                padding: const EdgeInsets.all(OrdoSpacing.lg),
                child: Text(
                  l10n.auditEmpty,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const new({required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final local = MaterialLocalizations.of(context);
    final at = entry.at.toLocal();
    final when =
        '${local.formatShortDate(at)}, '
        '${local.formatTimeOfDay(TimeOfDay.fromDateTime(at))}';
    final action = switch (entry.action) {
      'insert' => l10n.auditInsert,
      'update' => l10n.auditUpdate,
      'delete' => l10n.auditDelete,
      _ => entry.action,
    };
    final (icon, color) = switch (entry.action) {
      'insert' => (Icons.add_circle_outline, OrdoColors.success),
      'delete' => (Icons.remove_circle_outline, OrdoColors.danger),
      _ => (Icons.edit_outlined, OrdoColors.info),
    };
    final fields = entry.changes.entries.take(4).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
      child: OrdoCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: OrdoSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${auditEntityLabel(l10n, entry.entity)}: $action',
                    style: OrdoTypography.label,
                  ),
                  Text(
                    '${entry.actor ?? l10n.auditSystem} · $when',
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  for (final MapEntry(key: field, value: change) in fields)
                    Text(
                      auditChange(entry.action, field, change),
                      style: OrdoTypography.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
