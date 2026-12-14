import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Size;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:logging/logging.dart';
import 'package:ordo/features/stock/domain/imei.dart';

final _log = Logger('digits');

/// Камера, которая читает IMEI цифрами: с наклейки без штрихкода или с
/// экрана после `*#06#`. Распознаёт на телефоне, без сети и без снимков.
class DigitsReader extends ChangeNotifier {
  new({required this.onImeis});

  /// Подтверждённые номера кадра.
  final ValueChanged<List<Imei>> onImeis;

  CameraController? _camera;
  TextRecognizer? _recognizer;
  var _stabilizer = ImeiStabilizer();
  int _rotation = 0;
  bool _busy = false;
  bool _failed = false;
  DateTime _last = DateTime(2000);

  /// Не чаще трёх кадров в секунду: распознавание дорогое, а номер за
  /// треть секунды не меняется. Остальное время — плавная картинка.
  static const _interval = Duration(milliseconds: 330);

  /// `null` — камера ещё не готова.
  CameraController? get camera => _camera;
  bool get failed => _failed;

  Future<void> open() async {
    // Цифры читает ML Kit, а он есть только на телефоне.
    if (kIsWeb) {
      _failed = true;
      notifyListeners();
      return;
    }
    _failed = false;
    _stabilizer = ImeiStabilizer();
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
      _camera = camera;
      await camera.initialize();
      _recognizer = TextRecognizer();
      _rotation = back.sensorOrientation;
      await camera.startImageStream(_onFrame);
    } on Object catch (error, stack) {
      _log.warning('Камера цифр не открылась', error, stack);
      await _release();
      _failed = true;
    }
    notifyListeners();
  }

  Future<void> close() async {
    await _release();
    notifyListeners();
  }

  Future<void> _release() async {
    final camera = _camera;
    final recognizer = _recognizer;
    _camera = null;
    _recognizer = null;
    try {
      if (camera?.value.isStreamingImages ?? false) {
        await camera!.stopImageStream();
      }
      await camera?.dispose();
      await recognizer?.close();
    } on Object catch (error, stack) {
      _log.warning('Камера цифр не закрылась', error, stack);
    }
  }

  Future<void> setTorch({required bool on}) async {
    await _camera?.setFlashMode(on ? FlashMode.torch : FlashMode.off);
  }

  void _onFrame(CameraImage image) {
    final now = DateTime.now();
    if (_busy || _recognizer == null || now.difference(_last) < _interval) {
      return;
    }
    _last = now;
    _busy = true;
    unawaited(_recognize(image).whenComplete(() => _busy = false));
  }

  Future<void> _recognize(CameraImage image) async {
    final input = _input(image);
    final recognizer = _recognizer;
    if (input == null || recognizer == null) return;
    try {
      final text = await recognizer.processImage(input);
      if (_recognizer == null) return;
      final frame = Imei.findAll(text.text);
      _stabilizer.add(frame);
      // Отдаём то, что и сейчас в кадре, и уже прочитано дважды.
      final sure = _stabilizer.confirmed.where(frame.contains).toList();
      if (sure.isNotEmpty) onImeis(sure);
    } on Object catch (error, stack) {
      _log.fine('Кадр не распознан', error, stack);
    }
  }

  InputImage? _input(CameraImage image) {
    if (image.planes.isEmpty) return null;
    final rotation = InputImageRotationValue.fromRawValue(_rotation);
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
}
