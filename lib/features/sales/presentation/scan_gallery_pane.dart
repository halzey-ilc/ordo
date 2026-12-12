import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// IMEI с фото и есть ли такой телефон на складе.
typedef PhotoImeiRow = ({String display, bool onHand});

/// «Галерея»: фото коробки или накладной, под ним найденные IMEI. Свои
/// телефоны уже в чеке, незнакомые можно сразу принять на склад.
class ScanGalleryPane extends StatelessWidget {
  const new({
    required this.reading,
    required this.result,
    required this.onPick,
    this.photoPath,
    this.imeis = const [],
    this.onReceipt,
    super.key,
  });

  final bool reading;
  final String? result;
  final VoidCallback onPick;
  final String? photoPath;
  final List<PhotoImeiRow> imeis;

  /// Принять незнакомые IMEI. `null` — приход отсюда не открыть.
  final VoidCallback? onReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fresh = imeis.where((i) => !i.onHand).length;
    final receive = fresh > 0 ? onReceipt : null;
    final light = OrdoTypography.subhead.copyWith(
      color: OrdoColors.mutedOnDark,
    );
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          72,
          OrdoSpacing.lg,
          OrdoSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.scanGalleryTitle,
              style: OrdoTypography.title1.copyWith(
                color: OrdoColors.onGraphite,
              ),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(l10n.scanGalleryHint, style: light),
            const SizedBox(height: OrdoSpacing.lg),
            Expanded(
              child: photoPath == null && imeis.isEmpty
                  ? const Center(
                      child: Icon(
                        OrdoIcons.documentScannerOutlined,
                        size: 72,
                        color: OrdoColors.offline,
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        if (photoPath case final path?)
                          ClipRRect(
                            borderRadius: OrdoRadii.lgAll,
                            child: Image.file(
                              File(path),
                              height: 170,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              cacheWidth: 1080,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        for (final imei in imeis) _ImeiRow(imei: imei),
                      ],
                    ),
            ),
            if (result case final text?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.sm),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.head.copyWith(
                    color: OrdoColors.assistantMint,
                  ),
                ),
              ),
            if (receive != null) ...[
              OrdoButton(
                label: l10n.scanPhotoToReceipt(fresh),
                onPressed: receive,
              ),
              TextButton(
                onPressed: reading ? null : onPick,
                child: Text(
                  l10n.scanGalleryPick,
                  style: OrdoTypography.label.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
              ),
            ] else
              OrdoButton(
                label: l10n.scanGalleryPick,
                loading: reading,
                onPressed: onPick,
              ),
          ],
        ),
      ),
    );
  }
}

class _ImeiRow extends StatelessWidget {
  const new({required this.imei});

  final PhotoImeiRow imei;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: OrdoSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: OrdoColors.assistantSurface,
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Row(
        children: [
          const Icon(
            OrdoIcons.check,
            size: 18,
            color: OrdoColors.assistantMint,
          ),
          const SizedBox(width: OrdoSpacing.sm),
          Expanded(
            child: Text(
              imei.display,
              style: OrdoTypography.label.copyWith(
                color: OrdoColors.onGraphite,
              ),
            ),
          ),
          Text(
            imei.onHand ? l10n.scanPhotoOnHand : l10n.scanPhotoNew,
            style: OrdoTypography.footnote.copyWith(
              color: OrdoColors.mutedOnDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Найденное в «Пачке»: плашки последних товаров и «Найдено 3 из 5».
class ScanBatchFound extends StatelessWidget {
  const new({required this.names, required this.seen, super.key});

  /// Названия, новые в конце.
  final List<String> names;

  /// Сколько кодов увидела камера.
  final int seen;

  static const _visible = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (names.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: OrdoSpacing.sm,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: OrdoSpacing.xs,
          runSpacing: OrdoSpacing.xs,
          children: [
            for (final name in names.reversed.take(_visible))
              OrdoBadge('✓ $name', tone: OrdoBadgeTone.success),
          ],
        ),
        OrdoBadge(
          seen > names.length
              ? l10n.scanFoundOf(names.length, seen)
              : l10n.scanFound(names.length),
          tone: OrdoBadgeTone.accent,
        ),
      ],
    );
  }
}
