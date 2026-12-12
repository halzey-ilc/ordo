import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/debt_book.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/presentation/debt_tile.dart';
import 'package:ordo/features/sales/presentation/money_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Какие долги показать.
enum DebtFilter { all, overdue, week, installment }

/// Все должники: поиск по имени, телефону и товару, самые срочные сверху.
class DebtorsScreen extends ConsumerStatefulWidget {
  const new({this.initial = DebtFilter.all, super.key});

  final DebtFilter initial;

  @override
  ConsumerState<DebtorsScreen> createState() => _DebtorsScreenState();
}

class _DebtorsScreenState extends ConsumerState<DebtorsScreen> {
  late DebtFilter _filter = widget.initial;
  String _query = '';

  bool _found(DebtSummary d) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    final digits = query.replaceAll(RegExp(r'\D'), '');
    final phone = (d.customerPhone ?? '').replaceAll(RegExp(r'\D'), '');
    return d.customerName.toLowerCase().contains(query) ||
        (d.item ?? '').toLowerCase().contains(query) ||
        digits.length >= 3 && phone.contains(digits);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final book = DebtBook(
      ref.watch(openDebtsProvider).value ?? const [],
      today,
    );
    Set<String> ids(List<DuePayment> list) => {for (final p in list) p.debt.id};
    final overdue = ids(book.overdue);
    final week = ids(book.week);
    bool match(DebtSummary d, DebtFilter filter) => switch (filter) {
      DebtFilter.all => true,
      DebtFilter.overdue => overdue.contains(d.id),
      DebtFilter.week => week.contains(d.id),
      DebtFilter.installment => d.installment,
    };
    final shown = [
      for (final d in book.byUrgency)
        if (match(d, _filter) && _found(d)) d,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moneyDebtors)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: OrdoSearchField(
              hint: l10n.debtSearch,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          const SizedBox(height: OrdoSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: Row(
              children: [
                for (final filter in DebtFilter.values) ...[
                  OrdoChip(
                    label: switch (filter) {
                      DebtFilter.all => l10n.debtsTabAll,
                      DebtFilter.overdue => l10n.debtsTabOverdue,
                      DebtFilter.week => l10n.debtTabWeek,
                      DebtFilter.installment => l10n.debtFilterInstallment,
                    },
                    count: book.debts.where((d) => match(d, filter)).length,
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.xs),
          Expanded(
            child: shown.isEmpty
                ? SingleChildScrollView(
                    child: OrdoEmptyState(
                      icon: OrdoIcons.handshakeOutlined,
                      title: book.debts.isEmpty
                          ? l10n.moneyNoDebts
                          : l10n.debtSearchEmpty,
                      message: book.debts.isEmpty
                          ? l10n.moneyNoDebtsHint
                          : null,
                    ),
                  )
                : ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.only(bottom: OrdoSpacing.xxl),
                    itemCount: shown.length,
                    itemBuilder: (_, i) => OrdoGroupItem(
                      key: ValueKey(shown[i].id),
                      index: i,
                      count: shown.length,
                      child: DebtTile(debt: shown[i], today: today),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
