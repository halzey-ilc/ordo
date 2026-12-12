import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/cashier_payment.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_sheets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Нижняя плита кассы: итог, способ оплаты и «Принять».
class CashierCheckout extends ConsumerStatefulWidget {
  const new({required this.state, super.key});

  final CashierState state;

  @override
  ConsumerState<CashierCheckout> createState() => _CashierCheckoutState();
}

class _CashierCheckoutState extends ConsumerState<CashierCheckout> {
  /// Чек делят на два способа: нажатие добавляет способ, а не меняет.
  bool _split = false;

  /// Скидка, клиент и две оплаты раскрыты. Обычной продаже они не нужны.
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final vm = ref.read(cashierViewModelProvider.notifier);
    final empty = state.lines.isEmpty;
    // Способов уже два (вернули чек из истории): показываем раздельную оплату.
    final split = _split || state.methods.length > 1;
    // Уже дана скидка или выбран клиент — прятать это нельзя.
    final more =
        _more || split || state.discount.isPositive || state.customer != null;
    return Container(
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.sheetTop,
        boxShadow: OrdoShadows.raised,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.lg,
            OrdoSpacing.lg,
            OrdoSpacing.lg,
            OrdoSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Total(
                state: state,
                open: more,
                onMore: () => setState(() => _more = !_more),
              ),
              if (more) ...[
                const SizedBox(height: OrdoSpacing.sm),
                _Chips(
                  state: state,
                  split: split,
                  onSplit: () {
                    if (split) vm.selectMethod(state.methods.first);
                    setState(() => _split = !split);
                  },
                ),
              ],
              const SizedBox(height: OrdoSpacing.sm),
              _PayTrack(
                selected: state.methods,
                onTap: (method) =>
                    split ? vm.toggleMethod(method) : vm.selectMethod(method),
              ),
              if (state.methods.length == 2)
                Padding(
                  padding: const EdgeInsets.only(top: OrdoSpacing.sm),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: OrdoColors.background,
                      borderRadius: OrdoRadii.pillAll,
                    ),
                    child: CashierSplitSlider(state: state),
                  ),
                )
              else if (state.methods.length > 2)
                CashierSplits(state: state),
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(
                label: empty
                    ? l10n.cashierSubmit
                    : l10n.cashierAccept(state.toPay.format()),
                loading: state.isPosting,
                onPressed: empty ? null : () => completeCart(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const new({required this.state, required this.open, required this.onMore});

  final CashierState state;

  /// Скидка и клиент раскрыты под итогом.
  final bool open;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            expanded: open,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onMore,
              child: SizedBox(
                height: OrdoSizes.controlSmall,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        state.discount.isPositive
                            ? l10n.cashierTotalDiscount(state.discount.format())
                            : l10n.cashierTotalMore,
                        style: OrdoTypography.subhead.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    ),
                    Icon(
                      open ? OrdoIcons.expandMore : OrdoIcons.expandLess,
                      color: OrdoColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Semantics(
          label: '${l10n.cashierToPay} ${state.toPay.format()}',
          excludeSemantics: true,
          child: OrdoPrice(
            state.toPay,
            style: OrdoTypography.amountMedium,
            unitSize: 17,
          ),
        ),
      ],
    );
  }
}

/// Скидка, клиент, две оплаты.
class _Chips extends ConsumerWidget {
  const new({required this.state, required this.split, required this.onSplit});

  final CashierState state;
  final bool split;
  final VoidCallback onSplit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(cashierViewModelProvider.notifier);
    final empty = state.lines.isEmpty;
    return SizedBox(
      height: OrdoSizes.controlSmall,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final (label, selected, onTap) in [
            (
              l10n.cashierDiscountChip,
              state.discount.isPositive,
              empty ? null : () => showCartDiscountSheet(context),
            ),
            (
              state.customer?.name ?? l10n.cashierCustomerChip,
              state.customer != null,
              () async {
                final picked = await showCustomerSheet(context, state.customer);
                if (picked != null) vm.setCustomer(picked);
              },
            ),
            (l10n.cashierSplit, split, empty ? null : onSplit),
          ])
            Padding(
              padding: const EdgeInsets.only(right: OrdoSpacing.sm),
              child: _Chip(label: label, selected: selected, onTap: onTap),
            ),
        ],
      ),
    );
  }
}

/// Чип на белой плите: обычный белый чип на ней не виден.
class _Chip extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Pressable(
      onPressed: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? OrdoColors.primary : OrdoColors.background,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Text(
          label,
          style: OrdoTypography.label.copyWith(
            color: selected
                ? OrdoColors.onGraphite
                : onTap == null
                ? OrdoColors.muted
                : OrdoColors.primary,
          ),
        ),
      ),
    ),
  );
}

/// Способы оплаты на серой дорожке. Пять способов в ширину телефона не
/// помещаются, поэтому дорожка листается.
class _PayTrack extends StatelessWidget {
  const new({required this.selected, required this.onTap});

  final List<PaymentMethod> selected;
  final ValueChanged<PaymentMethod> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: OrdoSizes.minTouchTarget,
      decoration: const BoxDecoration(
        color: OrdoColors.surfaceSunken,
        borderRadius: OrdoRadii.pillAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(OrdoSpacing.xxs),
        children: [
          for (final method in PaymentMethod.values)
            Semantics(
              button: true,
              selected: selected.contains(method),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(method),
                child: AnimatedContainer(
                  duration: OrdoMotion.of(context, OrdoMotion.fast),
                  curve: OrdoMotion.curve,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: selected.contains(method)
                        ? OrdoColors.surface
                        : OrdoColors.transparent,
                    borderRadius: OrdoRadii.pillAll,
                    boxShadow: selected.contains(method)
                        ? OrdoShadows.thumb
                        : null,
                  ),
                  child: Text(
                    paymentLabel(l10n, method),
                    style: OrdoTypography.label.copyWith(
                      fontSize: 14,
                      color: selected.contains(method)
                          ? OrdoColors.graphite
                          : OrdoColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
