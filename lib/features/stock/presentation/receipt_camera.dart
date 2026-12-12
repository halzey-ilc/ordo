import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/imei_ocr.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Камера с верхней панелью: закрыть, «Пачка · N шт», распознать IMEI с
/// наклейки; под ней переключатель штрихкод / IMEI и подсказка.
class ReceiptCamera extends StatelessWidget {
  const new({
    required this.count,
    required this.mode,
    required this.paused,
    required this.justAdded,
    required this.onClose,
    required this.onMode,
    required this.onCode,
    required this.onImeis,
    super.key,
  });

  final int count;
  final ScanMode mode;
  final bool paused;
  final bool justAdded;
  final VoidCallback onClose;
  final ValueChanged<ScanMode> onMode;
  final Future<void> Function(String code) onCode;
  final Future<void> Function(List<Imei> imeis) onImeis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = OrdoTypography.footnote.copyWith(
      color: OrdoColors.mutedOnDark,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Узкая полоса, как в кассе: под ней переключатель и подсказка.
        CodeScanner(
          onCode: onCode,
          paused: paused,
          frame: const Size(280, 100),
        ),
        // Свайп по камере меняет режим: большой палец не тянется к вкладкам.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onHorizontalDragEnd: (details) {
              final speed = details.primaryVelocity ?? 0;
              if (speed.abs() < 200) return;
              final next = speed < 0 ? ScanMode.imei : ScanMode.barcode;
              if (next == mode) return;
              unawaited(HapticFeedback.selectionClick());
              onMode(next);
            },
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(OrdoSpacing.screen),
            child: Column(
              children: [
                Row(
                  children: [
                    OrdoCircleButton(
                      icon: OrdoIcons.close,
                      semanticLabel: l10n.commonClose,
                      dark: true,
                      onPressed: onClose,
                    ),
                    const Spacer(),
                    OrdoBadge(
                      l10n.receiptBatchCount(count),
                      tone: OrdoBadgeTone.accent,
                    ),
                    const Spacer(),
                    // Справа в углу фонарик сканера, кнопка OCR рядом с ним.
                    const SizedBox(width: OrdoSizes.minTouchTarget),
                  ],
                ),
                const Spacer(),
                // Переключатель внизу: верх и центр заняты прицелом.
                _ModeTabs(mode: mode, onChanged: onMode),
                const SizedBox(height: OrdoSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        justAdded
                            ? l10n.receiptScannedNext
                            : mode == ScanMode.imei
                            ? l10n.receiptAimImei
                            : l10n.receiptAimBarcode,
                        textAlign: TextAlign.center,
                        style: muted,
                      ),
                    ),
                    OcrImeiButton(dark: true, onImeis: onImeis),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Штрихкод / IMEI поверх камеры. Белая плашка — выбранный режим.
class _ModeTabs extends StatelessWidget {
  const new({required this.mode, required this.onChanged});

  final ScanMode mode;
  final ValueChanged<ScanMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(OrdoSpacing.xxs + 1),
      decoration: const BoxDecoration(
        color: OrdoColors.glassOnDark,
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in [
            (ScanMode.barcode, l10n.receiptModeBarcode),
            (ScanMode.imei, l10n.receiptModeImei),
          ])
            Semantics(
              selected: mode == value,
              button: true,
              child: Pressable(
                onPressed: () => onChanged(value),
                child: AnimatedContainer(
                  duration: OrdoMotion.of(context, OrdoMotion.fast),
                  curve: OrdoMotion.curve,
                  height: OrdoSizes.controlSmall - OrdoSpacing.xs,
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.xxl,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: mode == value
                        ? OrdoColors.surface
                        : OrdoColors.transparent,
                    borderRadius: OrdoRadii.smAll,
                  ),
                  child: Text(
                    label,
                    style: OrdoTypography.subhead.copyWith(
                      color: mode == value
                          ? OrdoColors.graphite
                          : OrdoColors.mutedOnDark,
                      fontWeight: mode == value
                          ? OrdoTypography.semibold
                          : OrdoTypography.medium,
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
