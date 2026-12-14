import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что помощник собирается записать. До «Да» ничего не меняется.
class AssistantConfirmCard extends StatefulWidget {
  const new({
    required this.change,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final AssistantChange change;
  final ValueChanged<AssistantChange> onConfirm;
  final VoidCallback onCancel;

  @override
  State<AssistantConfirmCard> createState() => _AssistantConfirmCardState();
}

class _AssistantConfirmCardState extends State<AssistantConfirmCard> {
  /// Варианты, которые человек снял.
  final _off = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final change = widget.change;
    final chosen = switch (change) {
      PriceChange(:final edits) => PriceChange([
        for (final e in edits)
          if (!_off.contains(e.variantId)) e,
      ]),
      ExpenseChange() => change,
    };
    final empty = chosen is PriceChange && chosen.edits.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrdoGroup(
          margin: EdgeInsets.zero,
          children: switch (change) {
            ExpenseChange(:final category, :final amount) => [
              OrdoRow(
                title: expenseLabel(l10n, category),
                subtitle: l10n.expenseFromTill,
                trailing: Text(amount.format(), style: OrdoTypography.head),
              ),
            ],
            PriceChange(:final edits) => [
              for (final edit in edits) _price(l10n, edit),
            ],
          },
        ),
        const SizedBox(height: OrdoSpacing.lg),
        OrdoButton(
          label: switch (chosen) {
            ExpenseChange() => l10n.aiYesExpense,
            PriceChange(:final edits) => l10n.aiYesPrices(edits.length),
          },
          onPressed: empty ? null : () => widget.onConfirm(chosen),
        ),
        const SizedBox(height: OrdoSpacing.sm),
        OrdoButton.secondary(label: l10n.aiNo, onPressed: widget.onCancel),
      ],
    );
  }

  Widget _price(AppLocalizations l10n, PriceEdit edit) {
    final on = !_off.contains(edit.variantId);
    return Semantics(
      selected: on,
      child: OrdoRow(
        leading: Icon(
          on ? OrdoIcons.checkCircle : OrdoIcons.circleOutlined,
          color: on ? OrdoColors.primary : OrdoColors.chevron,
        ),
        title: edit.title,
        subtitle: l10n.aiPriceWas(edit.from.format()),
        trailing: Text(edit.to.format(), style: OrdoTypography.head),
        chevron: false,
        onTap: () => setState(
          () => on ? _off.add(edit.variantId) : _off.remove(edit.variantId),
        ),
      ),
    );
  }
}

/// Обход магазина: каждая строка ведёт к делу, а не просто сообщает.
class AssistantCheckupCard extends StatelessWidget {
  const new({
    required this.checkup,
    required this.onAsk,
    required this.onOpen,
    super.key,
  });

  final AssistantCheckup checkup;
  final ValueChanged<String> onAsk;
  final ValueChanged<AssistantSection> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget row(
      String title, {
      required bool ok,
      required VoidCallback onTap,
      String? hint,
    }) => OrdoRow(
      leading: OrdoIconTile(
        ok ? OrdoIcons.check : OrdoIcons.priorityHigh,
        color: ok ? OrdoColors.success : OrdoColors.warning,
      ),
      title: title,
      subtitle: ok ? null : hint,
      onTap: ok ? null : onTap,
    );
    return OrdoGroup(
      margin: EdgeInsets.zero,
      children: [
        row(
          switch (checkup.cashOk) {
            true => l10n.aiGreetCash,
            false => l10n.aiGreetCashBad,
            null => l10n.aiCheckNoShift,
          },
          ok: checkup.cashOk ?? false,
          hint: l10n.aiCheckCashHint,
          onTap: () => onOpen(AssistantSection.people),
        ),
        row(
          l10n.aiCheckAlerts(checkup.alerts),
          ok: checkup.alerts == 0,
          hint: l10n.aiCheckAlertsHint,
          onTap: () => onOpen(AssistantSection.people),
        ),
        row(
          l10n.aiCheckDebts(checkup.overdue),
          ok: checkup.overdue == 0,
          hint: l10n.aiCheckDebtsHint(checkup.overdueSum.format()),
          onTap: () => onAsk(l10n.aiAskDebts),
        ),
        row(
          l10n.aiCheckOrders(checkup.runningOut),
          ok: checkup.runningOut == 0,
          hint: l10n.aiCheckOrdersHint,
          onTap: () => onAsk(l10n.aiAskOrder),
        ),
        row(
          l10n.aiCheckStale(checkup.stale),
          ok: checkup.stale == 0,
          hint: l10n.aiCheckStaleHint,
          onTap: () => onAsk(l10n.aiAskStale),
        ),
      ],
    );
  }
}

/// Что умеет «Турбо»: плитки в два столбца.
class AssistantTurboGrid extends StatelessWidget {
  const new({required this.items, super.key});

  final List<({IconData icon, String title, VoidCallback onTap})> items;

  @override
  Widget build(BuildContext context) {
    final skin = AssistantSkin.of(context);
    return Column(
      spacing: OrdoSpacing.sm,
      children: [
        for (var i = 0; i < items.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: OrdoSpacing.sm,
              children: [
                for (final item in items.skip(i).take(2))
                  Expanded(
                    child: OrdoEntrance(
                      order: i ~/ 2,
                      child: Pressable(
                        semanticLabel: item.title,
                        onPressed: item.onTap,
                        child: ExcludeSemantics(
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 96),
                            padding: const EdgeInsets.all(OrdoSpacing.md),
                            decoration: BoxDecoration(
                              color: skin.surface,
                              borderRadius: OrdoRadii.mdAll,
                              border: Border.all(
                                color: OrdoColors.assistantLine,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(item.icon, color: skin.glow),
                                const SizedBox(height: OrdoSpacing.sm),
                                Text(
                                  item.title,
                                  style: OrdoTypography.subhead.copyWith(
                                    color: OrdoColors.onGraphite,
                                    fontWeight: OrdoTypography.semibold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
