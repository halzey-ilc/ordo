import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/imei_ocr.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void opsToast(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

String opsFailureText(AppLocalizations l10n, StockOpsFailure failure) =>
    switch (failure) {
      OpsEmpty() => l10n.opsEmpty,
      OpsSameLocation() => l10n.opsSameLocation,
      OpsUnitNotHere() => l10n.opsUnitNotHere,
      OpsNotAllowed() => l10n.opsNotAllowed,
    };

String opsReasonLabel(AppLocalizations l10n, WriteOffReason reason) =>
    switch (reason) {
      WriteOffReason.damaged => l10n.opsReasonDamaged,
      WriteOffReason.defective => l10n.opsReasonDefective,
      WriteOffReason.lost => l10n.opsReasonLost,
      WriteOffReason.personalUse => l10n.opsReasonPersonal,
      WriteOffReason.other => l10n.opsReasonOther,
    };

/// Хвост IMEI для строки: «IMEI …2413». Полный номер — в истории телефона.
String opsImeiTail(AppLocalizations l10n, String imei) =>
    l10n.opsImeiTail(imei.length > 4 ? imei.substring(imei.length - 4) : imei);

/// Каркас складского экрана в духе F-05: «‹ Назад», крупный заголовок,
/// строка под ним, прокручиваемое тело и действие внизу.
class OpsPage extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.subtitle,
    this.backLabel,
    this.bottom,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Подпись «назад»: куда вернёмся. `null` — «Назад».
  final String? backLabel;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subtitle = this.subtitle;
    final bottom = this.bottom;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrdoSpacing.screen,
                    ),
                    sliver: SliverList.list(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(OrdoIcons.chevronLeft),
                            label: Text(backLabel ?? l10n.opsBack),
                          ),
                        ),
                        const SizedBox(height: OrdoSpacing.sm),
                        Text(title, style: OrdoTypography.largeTitle),
                        if (subtitle != null) ...[
                          const SizedBox(height: OrdoSpacing.xs + 2),
                          Text(
                            subtitle,
                            style: OrdoTypography.subhead.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ...children,
                  const SliverToBoxAdapter(
                    child: SizedBox(height: OrdoSpacing.lg),
                  ),
                ],
              ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrdoSpacing.screen,
                  OrdoSpacing.sm,
                  OrdoSpacing.screen,
                  OrdoSpacing.lg,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}

/// Обычный виджет внутри [OpsPage] с отступами экрана.
class OpsBox extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
    sliver: SliverToBoxAdapter(child: child),
  );
}

/// Заголовок раздела: «КУДА», «ТОВАРЫ · 4».
class OpsSection extends StatelessWidget {
  const new(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) =>
      SliverToBoxAdapter(child: OrdoSectionHeader(text, trailing: trailing));
}

/// Минус, число, плюс: количество штучного товара.
class OpsQtyStepper extends StatelessWidget {
  const new({required this.value, required this.onChanged, super.key});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.opsLess,
          onPressed: value > 0 ? () => onChanged(value - 1) : null,
          icon: const Icon(OrdoIcons.remove, color: OrdoColors.primary),
        ),
        SizedBox(
          width: OrdoSpacing.xxl,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: OrdoTypography.head,
          ),
        ),
        IconButton(
          tooltip: l10n.opsMore,
          onPressed: () => onChanged(value + 1),
          icon: const Icon(OrdoIcons.add, color: OrdoColors.primary),
        ),
      ],
    );
  }
}

/// Камера серией в тёмной шторке (как F-04): сканы идут подряд, шторка не
/// закрывается. [count] — сколько уже добавлено, для счётчика сверху.
Future<void> showOpsScanner(
  BuildContext context, {
  required Future<void> Function(String code) onCode,
  required ValueListenable<int> count,
}) => showOrdoSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: OrdoColors.night,
  shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
  clipBehavior: Clip.antiAlias,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CodeScanner(onCode: onCode, frame: const Size(280, 100)),
          Padding(
            padding: const EdgeInsets.all(OrdoSpacing.screen),
            child: Column(
              children: [
                Row(
                  children: [
                    OrdoCircleButton(
                      icon: OrdoIcons.close,
                      semanticLabel: l10n.commonClose,
                      dark: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    ValueListenableBuilder(
                      valueListenable: count,
                      builder: (context, value, _) => OrdoBadge(
                        l10n.opsScannedCount(value),
                        tone: OrdoBadgeTone.accent,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: OrdoSizes.minTouchTarget),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.opsScanHint,
                        textAlign: TextAlign.center,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.mutedOnDark,
                        ),
                      ),
                    ),
                    OcrImeiButton(
                      dark: true,
                      onImeis: (found) => onCode(found.first.value),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);
