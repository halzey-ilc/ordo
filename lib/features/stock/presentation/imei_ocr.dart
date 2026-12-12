import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Снимок наклейки или коробки → IMEI. Распознавание идёт на телефоне
/// (ML Kit, латиница): без сети, фото никуда не уходит и не сохраняется.
///
/// Возвращает найденные IMEI по порядку: на коробке двухсимочного телефона
/// их два. Пустой список — отмена или ничего не нашлось (экран уже сказал
/// об этом пользователю).
Future<List<Imei>> readImeisFromPhoto(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final photo = await ImagePicker().pickImage(
    source: ImageSource.camera,
    // Цифры на наклейке мелкие: больше пикселей — меньше ошибок.
    maxWidth: 2400,
    maxHeight: 2400,
    imageQuality: 92,
    requestFullMetadata: false,
  );
  if (photo == null) return const [];

  final recognizer = TextRecognizer();
  try {
    final text = await recognizer.processImage(
      InputImage.fromFilePath(photo.path),
    );
    final found = Imei.findAll(text.text);
    if (found.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.ocrNotFound)));
    }
    return found;
  } on Object {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.ocrFailed)));
    return const [];
  } finally {
    await recognizer.close();
  }
}

/// Живое распознавание: камера читает IMEI прямо в видоискателе — с
/// наклейки, коробки или экрана другого телефона после `*#06#`. Без
/// снимка и без сети. Пустой список — закрыли, ничего не взяв.
Future<List<Imei>> readImeisLive(BuildContext context) async =>
    await Navigator.of(context).push<List<Imei>>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const LiveImeiScanner(),
      ),
    ) ??
    const [];

/// Кнопка «IMEI с наклейки или экрана» для экранов со сканером.
class OcrImeiButton extends StatelessWidget {
  const new({required this.onImeis, this.dark = false, super.key});

  /// Найденные IMEI, не пустой список.
  final Future<void> Function(List<Imei> imeis) onImeis;

  /// На тёмном фоне камеры.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.ocrButton,
      icon: Icon(
        OrdoIcons.documentScannerOutlined,
        color: dark ? OrdoColors.onGraphite : null,
      ),
      onPressed: () async {
        final found = await readImeisLive(context);
        if (found.isNotEmpty) await onImeis(found);
      },
    );
  }
}

/// Видоискатель, который ищет IMEI в тексте каждого кадра.
class LiveImeiScanner extends StatefulWidget {
  const new({super.key});

  @override
  State<LiveImeiScanner> createState() => _LiveImeiScannerState();
}

class _LiveImeiScannerState extends State<LiveImeiScanner> {
  final _recognizer = TextRecognizer();
  final _stabilizer = ImeiStabilizer();
  CameraController? _camera;
  CameraDescription? _description;
  bool _failed = false;
  bool _busy = false;
  bool _torch = false;
  bool _closing = false;
  DateTime _lastFrame = DateTime(2000);

  /// Не чаще трёх кадров в секунду: распознавание дорогое, а номер на
  /// наклейке за треть секунды не меняется. Остальное время — плавная
  /// картинка и холодный телефон.
  static const _interval = Duration(milliseconds: 330);

  @override
  void initState() {
    super.initState();
    CodeScanner.cameraTakenOver.value++;
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final camera = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        // ML Kit на Android принимает NV21, на iOS — BGRA.
        imageFormatGroup: Platform.isIOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.nv21,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return;
      }
      _description = back;
      setState(() => _camera = camera);
      await camera.startImageStream(_onFrame);
    } on Object catch (e) {
      debugPrint('Живое распознавание IMEI: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onFrame(CameraImage image) {
    final now = DateTime.now();
    if (_busy || _closing || now.difference(_lastFrame) < _interval) return;
    _lastFrame = now;
    _busy = true;
    unawaited(_recognize(image).whenComplete(() => _busy = false));
  }

  Future<void> _recognize(CameraImage image) async {
    final input = _inputImage(image);
    if (input == null) return;
    final text = await _recognizer.processImage(input);
    if (!mounted || _closing) return;
    if (_stabilizer.add(Imei.findAll(text.text))) {
      await scanFeedback(ok: true);
      if (!mounted) return;
      setState(() {});
      // На экране *#06# и на коробке двухсимочного — два номера:
      // второй обычно рядом, его ждать не надо.
      if (_stabilizer.confirmed.length >= 2) _finish();
    }
  }

  InputImage? _inputImage(CameraImage image) {
    final description = _description;
    if (description == null || image.planes.isEmpty) return null;
    final rotation = InputImageRotationValue.fromRawValue(
      description.sensorOrientation,
    );
    final format = InputImageFormatValue.fromRawValue(image.format.raw as int);
    if (rotation == null || format == null) return null;
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  void _finish() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop(_stabilizer.confirmed);
  }

  Future<void> _fromPhoto() async {
    // Снимок делает системная камера: свою отпускаем на это время.
    await _camera?.stopImageStream();
    if (!mounted) return;
    final found = await readImeisFromPhoto(context);
    if (!mounted) return;
    if (found.isNotEmpty) {
      _closing = true;
      Navigator.of(context).pop(found);
      return;
    }
    await _camera?.startImageStream(_onFrame);
  }

  @override
  void dispose() {
    _closing = true;
    final camera = _camera;
    unawaited(() async {
      try {
        if (camera?.value.isStreamingImages ?? false) {
          await camera!.stopImageStream();
        }
        await camera?.dispose();
      } finally {
        await _recognizer.close();
        CodeScanner.cameraTakenOver.value--;
      }
    }());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      // Фон тёмный: значки строки состояния светлые, иначе их не видно.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final camera = _camera;
    final found = _stabilizer.confirmed;
    return Scaffold(
      backgroundColor: OrdoColors.graphite,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (camera != null && camera.value.isInitialized)
              Center(child: CameraPreview(camera))
            else if (_failed)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(OrdoSpacing.xl),
                  child: Text(
                    l10n.scannerUnavailable,
                    textAlign: TextAlign.center,
                    style: OrdoTypography.body.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                ),
              )
            else
              const Center(child: CircularProgressIndicator()),
            // Рамка: сюда наклейку или экран с *#06#.
            Center(
              child: Container(
                width: 300,
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: OrdoRadii.xlAll,
                  border: Border.all(
                    color: found.isEmpty
                        ? const Color(0xE6FFFFFF)
                        : OrdoColors.accent,
                    width: 3,
                  ),
                ),
              ),
            ),
            Positioned(
              top: OrdoSpacing.sm,
              left: OrdoSpacing.sm,
              child: IconButton(
                tooltip: l10n.commonClose,
                onPressed: () => Navigator.of(context).pop(const <Imei>[]),
                icon: const Icon(OrdoIcons.close, color: OrdoColors.onGraphite),
              ),
            ),
            Positioned(
              top: OrdoSpacing.sm,
              right: OrdoSpacing.sm,
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.ocrFromPhoto,
                    onPressed: _fromPhoto,
                    icon: const Icon(
                      OrdoIcons.photoCameraOutlined,
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.scannerTorch,
                    onPressed: camera == null
                        ? null
                        : () async {
                            await camera.setFlashMode(
                              _torch ? FlashMode.off : FlashMode.torch,
                            );
                            setState(() => _torch = !_torch);
                          },
                    icon: Icon(
                      _torch ? OrdoIcons.flashlightOn : OrdoIcons.flashlightOff,
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: OrdoSpacing.screen,
              right: OrdoSpacing.screen,
              bottom: OrdoSpacing.lg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    found.isEmpty ? l10n.ocrLiveHint : l10n.ocrLiveFound,
                    textAlign: TextAlign.center,
                    style: OrdoTypography.body.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  for (final imei in found)
                    Padding(
                      padding: const EdgeInsets.only(top: OrdoSpacing.xs),
                      child: Text(
                        imei.display,
                        textAlign: TextAlign.center,
                        style: OrdoTypography.subtitle.copyWith(
                          color: OrdoColors.accent,
                        ),
                      ),
                    ),
                  if (found.isNotEmpty) ...[
                    const SizedBox(height: OrdoSpacing.md),
                    OrdoButton(
                      label: l10n.ocrLiveDone(found.length),
                      onPressed: _finish,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
