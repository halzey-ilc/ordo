import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/presentation/scan_frame.dart';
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
    this.frameAlignment = Alignment.center,
    this.batch = false,
    this.onSeen,
    super.key,
  });

  /// Сколько разных кодов увидела пачка, включая незнакомые.
  final ValueChanged<int>? onSeen;

  /// Берёт все коды кадра, а не первый: коробки лежат рядом.
  final bool batch;

  /// Кнопка фонарика в углу. В кассе угол занят своими кнопками.
  final bool showTorch;

  /// Где стоит рамка: в кассе снизу лежат кнопки, она чуть выше середины.
  final Alignment frameAlignment;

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

  /// Коды, уже отданные в режиме пачки.
  final _seen = <String>{};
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
    if (widget.batch) {
      await _onBatch(capture);
      return;
    }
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

  Future<void> _onBatch(BarcodeCapture capture) async {
    _busy = true;
    try {
      final fresh = [
        for (final b in capture.barcodes)
          if (b.rawValue?.trim() case final code?
              when isPlausibleCode(code) && !_seen.contains(code))
            code,
      ];
      if (fresh.isEmpty) return;
      widget.onSeen?.call({..._seen, ...fresh}.length);
      for (final code in fresh) {
        if (!_seen.add(code)) continue;
        await widget.onCode(code);
        if (!mounted) return;
      }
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
        // Края темнее: белый текст читается и на светлой коробке.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: OrdoGradients.camera),
          ),
        ),
        // Рамка прицела.
        Align(
          alignment: widget.frameAlignment,
          child: ScanFrame(size: widget.frame, paused: widget.paused),
        ),
        if (widget.showTorch)
          Positioned(
            top: MediaQuery.paddingOf(context).top + OrdoSpacing.sm,
            right: OrdoSpacing.lg,
            child: OrdoCircleButton(
              dark: true,
              semanticLabel: AppLocalizations.of(context).scannerTorch,
              onPressed: () async {
                await _controller.toggleTorch();
                setState(() => _torch = !_torch);
              },
              icon: _torch ? OrdoIcons.flashlightOn : OrdoIcons.flashlightOff,
            ),
          ),
      ],
    );
  }
}
