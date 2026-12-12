import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Короткие выводы паспорта для переписки: долг, гарантия, батарея.
List<String> passportFacts(BuildContext context, ItemPassport p) {
  final l10n = AppLocalizations.of(context);
  final until = p.warrantyUntil;
  return [
    if (p.hasOpenDebt) l10n.passportHasDebt else l10n.passportNoDebt,
    if (until != null && until.isAfter(DateTime.now()))
      l10n.orderWarrantyUntil(
        MaterialLocalizations.of(context).formatMediumDate(until),
      )
    else
      l10n.passportNoWarranty,
    if (p.batteryPct case final b?) l10n.cashierBattery(b),
  ];
}

/// Паспорт вещи: история телефона по IMEI во всех магазинах Ordo.
class PassportScreen extends ConsumerStatefulWidget {
  const new({this.attachLabel, super.key});

  /// Экран открыли из переписки: найденный паспорт можно приложить, и он
  /// вернётся результатом экрана.
  final String? attachLabel;

  @override
  ConsumerState<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends ConsumerState<PassportScreen> {
  final _imei = TextEditingController();
  ItemPassport? _passport;
  bool _busy = false;

  @override
  void dispose() {
    _imei.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .passport(_imei.text);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        setState(() => _passport = value);
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = _passport;
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.passportTitle, style: OrdoTypography.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          Text(
            l10n.passportIntro,
            style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.md),
          OrdoTextField(
            label: 'IMEI',
            hint: l10n.passportImeiHint,
            controller: _imei,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _check(),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoButton(
            label: l10n.passportCheck,
            onPressed: _busy ? null : _check,
          ),
          const SizedBox(height: OrdoSpacing.lg),
          if (p != null && !p.found)
            Text(
              l10n.passportNotFound,
              textAlign: TextAlign.center,
              style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
            ),
          if (p != null && p.found) ...[
            if (widget.attachLabel case final label?) ...[
              OrdoButton(
                label: label,
                onPressed: () => Navigator.of(context).pop(p),
              ),
              const SizedBox(height: OrdoSpacing.md),
            ],
            Container(
              padding: const EdgeInsets.all(OrdoSpacing.lg),
              decoration: const BoxDecoration(
                color: OrdoColors.graphite,
                borderRadius: OrdoRadii.xlAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.productName ?? '',
                    style: OrdoTypography.headline.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  Text(
                    [
                      if (p.variantName case final v? when v.isNotEmpty) v,
                      if (p.batteryPct case final b?) l10n.cashierBattery(b),
                    ].join(' · '),
                    style: OrdoTypography.bodySmall.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.sm),
                  Text(
                    'IMEI ${p.imeiMasked ?? ''}',
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            _Check(
              ok: !p.hasOpenDebt,
              text: p.hasOpenDebt ? l10n.passportHasDebt : l10n.passportNoDebt,
            ),
            _Check(
              ok: p.warrantyUntil?.isAfter(DateTime.now()) ?? false,
              text: switch (p.warrantyUntil) {
                final until? when until.isAfter(DateTime.now()) =>
                  l10n.orderWarrantyUntil(dates.formatMediumDate(until)),
                _ => l10n.passportNoWarranty,
              },
            ),
            const SizedBox(height: OrdoSpacing.md),
            Text(l10n.passportHistory, style: OrdoTypography.subtitle),
            const SizedBox(height: OrdoSpacing.sm),
            for (final e in p.history)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(
                  e.at == null ? '' : '${e.at!.year}',
                  style: OrdoTypography.label,
                ),
                title: Text(switch (e.kind) {
                  'sold' => l10n.passportSold,
                  'trade_in' => l10n.passportTradeIn,
                  _ => l10n.passportReceived,
                }, style: OrdoTypography.label),
                subtitle: Text(
                  [
                    e.shop,
                    if (e.at case final at?) dates.formatMediumDate(at),
                  ].join(' · '),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const new({required this.ok, required this.text});

  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
    child: Row(
      children: [
        Icon(
          ok ? OrdoIcons.checkCircle : OrdoIcons.errorOutline,
          color: ok ? OrdoColors.success : OrdoColors.warning,
          size: 20,
        ),
        const SizedBox(width: OrdoSpacing.sm),
        Expanded(child: Text(text, style: OrdoTypography.body)),
      ],
    ),
  );
}
