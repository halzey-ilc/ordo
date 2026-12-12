import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Сколько секунд продажу можно вернуть одним касанием.
const _undoSeconds = 5;

/// «Продано»: сумма, оплата, чек покупателю и 5 секунд на «Вернуть».
class SaleDoneScreen extends ConsumerStatefulWidget {
  const new({required this.sale, super.key});

  final CompletedSale sale;

  @override
  ConsumerState<SaleDoneScreen> createState() => _SaleDoneScreenState();
}

class _SaleDoneScreenState extends ConsumerState<SaleDoneScreen> {
  late int _left = CashierViewModel.canUndo(widget.sale) ? _undoSeconds : 0;
  Timer? _timer;
  bool _undoing = false;

  @override
  void initState() {
    super.initState();
    if (_left > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _left--);
        if (_left <= 0) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _undo() async {
    _timer?.cancel();
    setState(() => _undoing = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(cashierViewModelProvider.notifier)
        .undo(widget.sale);
    if (!mounted) return;
    if (result.isOk) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saleUndone)));
      Navigator.of(context).pop();
    } else {
      setState(() {
        _undoing = false;
        _left = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) =>
      // Фон тёмный: значки строки состояния светлые, иначе их не видно.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = widget.sale.draft;
    final phone = draft.customer?.phone;
    final payments = [
      for (final MapEntry(:key, :value) in draft.payments.entries)
        '${paymentLabel(l10n, key)} ${value.format()}',
      if (draft.change case final change? when change.isPositive)
        l10n.cashierChange(change.format()),
    ].join(' · ');
    final now = DateTime.now();
    final warranties = [
      for (final line in draft.lines)
        if (line.variant.warrantyMonths case final m?)
          l10n.saleWarrantyUntil(
            line.imei == null
                ? line.variant.title
                : 'IMEI …${line.imei!.substring(line.imei!.length - 4)}',
            DateFormat(
              'd MMMM yyyy',
              'ru',
            ).format(DateTime(now.year, now.month + m, now.day)),
          ),
    ];
    final dim = OrdoTypography.subhead.copyWith(color: OrdoColors.mutedOnDark);
    return Scaffold(
      backgroundColor: OrdoColors.night,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.lg),
          children: [
            const SizedBox(height: OrdoSpacing.xl),
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: OrdoColors.accent,
                  borderRadius: BorderRadius.circular(44),
                ),
                child: const Icon(
                  OrdoIcons.check,
                  size: 48,
                  color: OrdoColors.graphite,
                ),
              ),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            Text(
              l10n.saleDoneSold,
              textAlign: TextAlign.center,
              style: OrdoTypography.title2.copyWith(
                color: OrdoColors.mutedOnDark,
              ),
            ),
            Text(
              draft.toPay.format(),
              textAlign: TextAlign.center,
              style: OrdoTypography.display.copyWith(
                color: OrdoColors.onGraphite,
              ),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(payments, textAlign: TextAlign.center, style: dim),
            if (phone != null || warranties.isNotEmpty) ...[
              const SizedBox(height: OrdoSpacing.xl),
              Text(
                l10n.saleReceiptTo.toUpperCase(),
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.mutedOnDark,
                ),
              ),
              const SizedBox(height: OrdoSpacing.sm),
              _DarkGroup(
                children: [
                  if (phone != null)
                    _DarkRow(
                      icon: OrdoIcons.chatOutlined,
                      title: l10n.saleDoneWhatsApp,
                      subtitle: phone,
                      onTap: () => openWhatsApp(phone, _receipt(l10n)),
                    ),
                  for (final w in warranties)
                    _DarkRow(icon: OrdoIcons.verifiedOutlined, title: w),
                ],
              ),
            ],
            if (_left > 0 || _undoing) ...[
              const SizedBox(height: OrdoSpacing.lg),
              _DarkGroup(
                children: [
                  _DarkRow(
                    icon: OrdoIcons.undo,
                    title: l10n.saleUndoHint,
                    trailing: OrdoButton.small(
                      label: _undoing
                          ? l10n.saleUndo
                          : '${l10n.saleUndo} · $_left',
                      variant: OrdoButtonVariant.plain,
                      onPressed: _undoing ? null : _undo,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: OrdoSpacing.xxl),
            OrdoButton(
              label: l10n.saleDoneNext,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  String _receipt(AppLocalizations l10n) {
    final draft = widget.sale.draft;
    final lines = [
      for (final line in draft.lines)
        [
          line.variant.title,
          if (line.imei case final imei?) '(IMEI $imei)',
          if (line.qty > 1) 'x${line.qty}',
          '— ${line.total.format()}',
        ].join(' '),
      if (draft.tradeIn case final t?)
        'Trade-in ${t.variant.title} — ${(-t.valuation).format()}',
      l10n.saleReceiptTotal(draft.toPay.format()),
      if (draft.payments[PaymentMethod.debt] case final debt?)
        l10n.saleReceiptDebt(debt.format()),
      for (final line in draft.lines)
        if (line.variant.warrantyMonths case final m?)
          l10n.saleReceiptWarranty(line.variant.title, m),
    ];
    return lines.join('\n');
  }
}

/// Группа на тёмном экране.
class _DarkGroup extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: OrdoColors.graphiteRaised,
      borderRadius: OrdoRadii.lgAll,
    ),
    child: Column(children: children),
  );
}

class _DarkRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: OrdoColors.accent),
          const SizedBox(width: OrdoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: OrdoTypography.callout.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.mutedOnDark,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
    return onTap == null ? row : Pressable(onPressed: onTap, child: row);
  }
}
