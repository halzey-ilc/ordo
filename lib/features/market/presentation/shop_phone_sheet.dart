import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Номер магазина для покупателей: WhatsApp, Telegram и звонок. Пустое
/// поле убирает номер с витрины.
Future<void> showShopPhoneSheet(BuildContext context, String orgId) =>
    showOrdoSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => _PhoneSheet(orgId: orgId),
    );

class _PhoneSheet extends ConsumerStatefulWidget {
  const new({required this.orgId});

  final String orgId;

  @override
  ConsumerState<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends ConsumerState<_PhoneSheet> {
  late final _phone = TextEditingController(
    text: ref.read(shopContactProvider(widget.orgId)).value?.phone ?? '+996',
  );
  late final _name = TextEditingController(
    text: ref.read(shopContactProvider(widget.orgId)).value?.name,
  );
  var _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    super.dispose();
  }

  String get _digits => _phone.text.replaceAll(RegExp(r'\D'), '');

  /// Только код страны — это пустое поле.
  bool get _empty => _digits.isEmpty || _digits == '996';

  bool get _valid => _empty || (_digits.length >= 9 && _digits.length <= 15);

  Future<void> _save() async {
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .setContact(
          widget.orgId,
          phone: _empty ? '' : _phone.text,
          name: _name.text.trim(),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok():
        ref.invalidate(shopContactProvider(widget.orgId));
        Navigator.of(context).pop();
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          OrdoSpacing.xl,
          OrdoSpacing.screen,
          OrdoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.shopMarketPhone, style: OrdoTypography.title2),
            const SizedBox(height: OrdoSpacing.md),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            TextField(
              controller: _name,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: l10n.shopMarketPhoneName,
                counterText: '',
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.shopMarketPhoneNote,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(
              label: l10n.shopMarketPhoneSave,
              loading: _busy,
              onPressed: _valid ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}
