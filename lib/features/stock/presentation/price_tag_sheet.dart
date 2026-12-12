import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/unit_hero.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Ценник телефона: картинка для печати или отправки клиенту.
Future<void> showPriceTag(BuildContext context, SerialUnit unit) =>
    showOrdoSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => PriceTagSheet(unit: unit),
    );

class PriceTagSheet extends StatefulWidget {
  const new({required this.unit, super.key});

  final SerialUnit unit;

  @override
  State<PriceTagSheet> createState() => _PriceTagSheetState();
}

class _PriceTagSheetState extends State<PriceTagSheet> {
  final GlobalKey _tag = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    final boundary =
        _tag.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _busy = true);
    try {
      // Вчетверо крупнее экрана: принтеру ценников нужны чёткие края QR.
      final image = await boundary.toImage(pixelRatio: 4);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ordo-cennik.png');
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.priceTagTitle, style: OrdoTypography.title2),
            const SizedBox(height: OrdoSpacing.lg),
            RepaintBoundary(
              key: _tag,
              child: _Tag(unit: widget.unit),
            ),
            const SizedBox(height: OrdoSpacing.md),
            Text(
              l10n.priceTagHint,
              textAlign: TextAlign.center,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(
              label: l10n.priceTagShare,
              loading: _busy,
              onPressed: _share,
            ),
          ],
        ),
      ),
    );
  }
}

/// Сам ценник. В QR — IMEI: касса находит телефон сканом ценника.
class _Tag extends StatelessWidget {
  const new({required this.unit});

  final SerialUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final variant = unit.variant;
    return Container(
      color: OrdoColors.surface,
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(variant.productName, style: OrdoTypography.title2),
                Text(
                  [
                    if (variant.variantName.isNotEmpty) variant.variantName,
                    conditionLabel(l10n, unit.condition),
                  ].join(' · '),
                  style: OrdoTypography.footnote,
                ),
                if (variant.warrantyMonths case final m?)
                  Text(l10n.unitWarranty(m), style: OrdoTypography.footnote),
                const SizedBox(height: OrdoSpacing.md),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    variant.salePrice.format(),
                    style: OrdoTypography.amountMedium,
                  ),
                ),
              ],
            ),
          ),
          if (unit.imei1 case final imei?) QrCodeView(data: imei, size: 88),
        ],
      ),
    );
  }
}
