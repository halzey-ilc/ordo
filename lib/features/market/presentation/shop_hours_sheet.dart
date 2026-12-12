import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Часы работы для покупателей: карта покажет «Открыто до 20:00».
Future<void> showShopHoursSheet(BuildContext context, String orgId) =>
    showOrdoSheet<void>(
      context: context,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => _HoursSheet(orgId: orgId),
    );

class _HoursSheet extends ConsumerStatefulWidget {
  const new({required this.orgId});

  final String orgId;

  @override
  ConsumerState<_HoursSheet> createState() => _HoursSheetState();
}

class _HoursSheetState extends ConsumerState<_HoursSheet> {
  late final ShopHours? _saved = ref
      .read(shopHoursProvider)
      .value?[widget.orgId];
  late String _opens = _saved?.opens ?? '10:00';
  late String _closes = _saved?.closes ?? '20:00';
  var _busy = false;

  Future<String?> _pick(String from) async {
    final [hour, minute] = from.split(':').map(int.parse).toList();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (time == null) return null;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(time.hour)}:${two(time.minute)}';
  }

  Future<void> _save(ShopHours? hours) async {
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .setHours(widget.orgId, hours);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok():
        ref.invalidate(shopHoursProvider);
        Navigator.of(context).pop();
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.xlg),
            child: Text(l10n.shopHours, style: OrdoTypography.title2),
          ),
          OrdoGroup(
            children: [
              OrdoRow(
                title: l10n.shopHoursOpens,
                trailing: Text(_opens, style: OrdoTypography.head),
                onTap: () async {
                  final time = await _pick(_opens);
                  if (time != null) setState(() => _opens = time);
                },
              ),
              OrdoRow(
                title: l10n.shopHoursCloses,
                trailing: Text(_closes, style: OrdoTypography.head),
                onTap: () async {
                  final time = await _pick(_closes);
                  if (time != null) setState(() => _closes = time);
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.lg),
            child: OrdoButton(
              label: l10n.shopMarketPhoneSave,
              loading: _busy,
              onPressed: _opens == _closes
                  ? null
                  : () => _save(ShopHours(opens: _opens, closes: _closes)),
            ),
          ),
          if (_saved != null)
            TextButton(
              onPressed: _busy ? null : () => _save(null),
              child: Text(l10n.shopHoursClear),
            ),
        ],
      ),
    );
  }
}
