import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Живые деньги, у которых есть свой счёт. «В долг» — не деньги.
const List<PaymentMethod> moneyAccounts = [
  PaymentMethod.cash,
  PaymentMethod.mbank,
  PaymentMethod.odengi,
  PaymentMethod.card,
];

Color accountColor(PaymentMethod method) => switch (method) {
  PaymentMethod.cash => OrdoColors.accountCash,
  PaymentMethod.mbank => OrdoColors.accountMbank,
  PaymentMethod.odengi => OrdoColors.accountOdengi,
  PaymentMethod.card => OrdoColors.accountCard,
  PaymentMethod.debt => OrdoColors.muted,
};

/// Знак счёта. Логотип банка — только из его официального файла: у MBank он
/// есть, у О!Денег пока буква.
class AccountMark extends StatelessWidget {
  const new(this.method, {this.size = 40, super.key});

  final PaymentMethod method;
  final double size;

  @override
  Widget build(BuildContext context) =>
      method == PaymentMethod.mbank ? MbankMark(size: size) : _tile();

  Widget _tile() => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: OrdoGradients.avatar(accountColor(method)),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: ExcludeSemantics(
      child: switch (method) {
        PaymentMethod.odengi => _letter('О!'),
        // Знак сома: «с» с чертой.
        PaymentMethod.cash => _letter('с', underline: true),
        PaymentMethod.card => _icon(OrdoIcons.accountBalanceWalletOutlined),
        PaymentMethod.debt ||
        PaymentMethod.mbank => _icon(OrdoIcons.handshakeOutlined),
      },
    ),
  );

  Widget _icon(IconData icon) =>
      Icon(icon, size: size * 0.52, color: OrdoColors.onGraphite);

  Widget _letter(String text, {bool underline = false}) => Text(
    text,
    style: OrdoTypography.head.copyWith(
      color: OrdoColors.onGraphite,
      fontSize: size * 0.42,
      height: 1,
      fontWeight: OrdoTypography.bold,
      decoration: underline ? TextDecoration.underline : null,
      decorationColor: OrdoColors.onGraphite,
      decorationThickness: 2,
    ),
  );
}

/// «12 декабря», в другом году — с годом.
String debtDay(DateTime day) => DateFormat(
  day.year == DateTime.now().year ? 'd MMMM' : 'd MMMM y',
  'ru',
).format(day);

/// Когда ждём платёж: «Опоздание 3 дня», «Платёж завтра», «Без срока».
String debtDueText(AppLocalizations l10n, DebtSummary debt, DateTime today) {
  final due = debt.nextDue;
  if (due == null) return l10n.debtNoDue;
  final late = debt.daysLate(today);
  if (late > 0) return l10n.debtLate(late);
  return switch (DateUtils.dateOnly(due)
      .difference(DateUtils.dateOnly(today))
      .inDays) {
    0 => l10n.debtDueToday,
    1 => l10n.debtDueTomorrow,
    _ => l10n.debtDueOn(debtDay(due)),
  };
}

/// Полоса из частей: доля каждого счёта. Растёт плавно.
class ShareBar extends StatelessWidget {
  const new({required this.parts, super.key});

  final List<({Color color, Money amount})> parts;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final p in parts)
        if (p.amount.isPositive) p,
    ];
    return SizedBox(
      height: 8,
      child: shown.isEmpty
          ? const DecoratedBox(
              decoration: BoxDecoration(
                color: OrdoColors.glassOnDark,
                borderRadius: OrdoRadii.pillAll,
              ),
            )
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: OrdoMotion.of(context, OrdoMotion.slow),
              curve: OrdoMotion.curve,
              builder: (context, value, child) => ClipRRect(
                borderRadius: OrdoRadii.pillAll,
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: child,
                ),
              ),
              child: Row(
                children: [
                  for (final (i, p) in shown.indexed) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      // Тысячными долями: flex не должен переполниться.
                      flex: _share(p.amount, shown),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.color,
                          borderRadius: OrdoRadii.pillAll,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  static int _share(Money amount, List<({Color color, Money amount})> parts) {
    final total = parts.fold(0, (sum, p) => sum + p.amount.amountMinor);
    return (amount.amountMinor * 1000 ~/ total).clamp(10, 1000);
  }
}

/// Полоса оплаченного в строке должника.
class PaidBar extends StatelessWidget {
  const new({required this.debt, required this.late, super.key});

  final DebtSummary debt;
  final bool late;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: OrdoRadii.pillAll,
    child: TweenAnimationBuilder<double>(
      tween: Tween(
        end: debt.principal.amountMinor == 0
            ? 0
            : debt.paid.amountMinor / debt.principal.amountMinor,
      ),
      duration: OrdoMotion.of(context, OrdoMotion.slow),
      curve: OrdoMotion.curve,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 6,
        backgroundColor: OrdoColors.surfaceSunken,
        color: late ? OrdoColors.danger : OrdoColors.primary,
      ),
    ),
  );
}
