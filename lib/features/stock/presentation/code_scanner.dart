import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Звук и вибрация после скана: продавец не смотрит в экран в серии.
Future<void> scanFeedback({required bool ok}) async {
  if (ok) {
    await HapticFeedback.mediumImpact();
    await SystemSound.play(SystemSoundType.click);
  } else {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.heavyImpact();
  }
}

/// Похоже ли на настоящий код. Камера иногда «видит» код в узоре или
/// на экране ноутбука и отдаёт мусор вроде `!`: такое не показываем.
bool isPlausibleCode(String code) =>
    code.length >= 4 &&
    RegExp('[0-9A-Za-z]').hasMatch(code) &&
    !RegExp(r'[\x00-\x1F\x7F]').hasMatch(code);

/// Камера со сканером штрихкодов, QR и DataMatrix. Работает без интернета.
///
/// Один и тот же код подряд не срабатывает дважды: камера видит коробку
/// несколько кадров, а продавцу нужен один скан.
class CodeScanner extends StatefulWidget {
  const new({
    required this.onCode,
    this.paused = false,
    this.frame = const Size(260, 160),
    this.showTorch = true,
    super.key,
  });

  /// Кнопка фонарика в углу. В кассе угол занят своими кнопками.
  final bool showTorch;

  /// Размер рамки прицела. В кассе узкая полоса под штрихкод и IMEI.
  final Size frame;

  /// Сколько экранов сейчас держат камеру сами (живое распознавание IMEI).
  /// Пока больше нуля, сканер отпускает камеру: две открытые камеры
  /// в одном приложении Android не даёт.
  static final cameraTakenOver = ValueNotifier<int>(0);

  final Future<void> Function(String code) onCode;

  /// Пока показана карточка, новые сканы не принимаем.
  final bool paused;

  @override
  State<CodeScanner> createState() => _CodeScannerState();
}

class _CodeScannerState extends State<CodeScanner> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
      BarcodeFormat.dataMatrix,
    ],
  );
  String? _last;
  DateTime _lastAt = DateTime(2000);
  bool _busy = false;
  bool _torch = false;

  @override
  void initState() {
    super.initState();
    CodeScanner.cameraTakenOver.addListener(_onTakeOver);
  }

  void _onTakeOver() {
    if (CodeScanner.cameraTakenOver.value > 0) {
      unawaited(_controller.stop());
    } else {
      unawaited(_controller.start());
    }
  }

  @override
  void dispose() {
    CodeScanner.cameraTakenOver.removeListener(_onTakeOver);
    unawaited(_controller.dispose());
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (widget.paused || _busy) return;
    final code = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .map((c) => c.trim())
        .where(isPlausibleCode)
        .firstOrNull;
    if (code == null) return;
    final now = DateTime.now();
    if (code == _last && now.difference(_lastAt).inSeconds < 3) return;
    _last = code;
    _lastAt = now;
    _busy = true;
    try {
      await widget.onCode(code);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: (capture) => unawaited(_onDetect(capture)),
          errorBuilder: (context, error) => ColoredBox(
            color: OrdoColors.graphite,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.xl),
                child: Text(
                  error.errorCode == MobileScannerErrorCode.permissionDenied
                      ? AppLocalizations.of(context).scannerNoPermission
                      : AppLocalizations.of(context).scannerUnavailable,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.body.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Рамка прицела.
        Center(
          child: Container(
            width: widget.frame.width,
            height: widget.frame.height,
            decoration: BoxDecoration(
              borderRadius: OrdoRadii.horn(18),
              border: Border.all(
                color: widget.paused
                    ? OrdoColors.accent
                    : const Color(0xE6FFFFFF),
                width: 3,
              ),
            ),
          ),
        ),
        if (widget.showTorch)
          Positioned(
            top: OrdoSpacing.sm,
            right: OrdoSpacing.sm,
            child: IconButton(
              tooltip: AppLocalizations.of(context).scannerTorch,
              onPressed: () async {
                await _controller.toggleTorch();
                setState(() => _torch = !_torch);
              },
              icon: Icon(
                _torch ? Icons.flashlight_on : Icons.flashlight_off,
                color: OrdoColors.onGraphite,
              ),
            ),
          ),
      ],
    );
  }
}
