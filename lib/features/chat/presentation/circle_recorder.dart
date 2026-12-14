import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Снятый кружок.
typedef CircleVideo = ({Uint8List bytes, Duration duration});

/// Съёмка видео-кружка: показать товар так, как его видно в руке.
/// `null` — закрыли, ничего не сняв.
Future<CircleVideo?> recordCircle(BuildContext context) => Navigator.of(context)
    .push<CircleVideo>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const _CircleRecorder(),
      ),
    );

class _CircleRecorder extends StatefulWidget {
  const new();

  @override
  State<_CircleRecorder> createState() => _CircleRecorderState();
}

class _CircleRecorderState extends State<_CircleRecorder> {
  /// Минута, как у привычных мессенджеров: файл остаётся в пределах 20 МБ.
  static const _limit = Duration(seconds: 60);

  final _watch = Stopwatch();
  List<CameraDescription> _cameras = const [];
  CameraController? _camera;
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    CodeScanner.cameraTakenOver.value++;
    unawaited(_open(CameraLensDirection.back));
  }

  Future<void> _open(CameraLensDirection side) async {
    final old = _camera;
    setState(() => _camera = null);
    await old?.dispose();
    try {
      if (_cameras.isEmpty) _cameras = await availableCameras();
      final camera = CameraController(
        _cameras.firstWhere(
          (c) => c.lensDirection == side,
          orElse: () => _cameras.first,
        ),
        // Кружок 240 точек: 480p хватает, и минута весит несколько мегабайт.
        ResolutionPreset.medium,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return;
      }
      setState(() => _camera = camera);
    } on Object catch (e) {
      debugPrint('Видео-кружок: $e');
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.chatCircleFailed)));
      Navigator.of(context).pop();
    }
  }

  Future<void> _toggle() async {
    final camera = _camera;
    if (camera == null || _busy) return;
    _busy = true;
    try {
      if (!camera.value.isRecordingVideo) {
        await camera.startVideoRecording();
        _watch.start();
        unawaited(HapticFeedback.mediumImpact());
        _tick = Timer.periodic(const Duration(milliseconds: 100), (_) {
          if (mounted) setState(() {});
          if (_watch.elapsed >= _limit) unawaited(_toggle());
        });
        if (mounted) setState(() {});
      } else {
        _tick?.cancel();
        _watch.stop();
        final shot = await camera.stopVideoRecording();
        final bytes = await shot.readAsBytes();
        if (!kIsWeb) await File(shot.path).delete();
        if (mounted) {
          Navigator.of(context).pop((bytes: bytes, duration: _watch.elapsed));
        }
      }
    } on Object catch (e) {
      debugPrint('Видео-кружок: $e');
      if (mounted) Navigator.of(context).pop();
    } finally {
      _busy = false;
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_camera?.dispose());
    CodeScanner.cameraTakenOver.value--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final camera = _camera;
    final recording = camera?.value.isRecordingVideo ?? false;
    final size = MediaQuery.sizeOf(context).width - OrdoSpacing.xxxl;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: OrdoColors.night,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: l10n.chatCancel,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    OrdoIcons.close,
                    color: OrdoColors.onGraphite,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox.square(
                dimension: size,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(OrdoSpacing.sm),
                      child: ClipOval(
                        child: camera == null
                            ? const ColoredBox(color: OrdoColors.torgSurface)
                            : FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: size,
                                  child: CameraPreview(camera),
                                ),
                              ),
                      ),
                    ),
                    CircularProgressIndicator(
                      value: _watch.elapsedMilliseconds / _limit.inMilliseconds,
                      strokeWidth: 4,
                      color: OrdoColors.accent,
                      backgroundColor: OrdoColors.glassOnDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: OrdoSpacing.lg),
              Text(
                mediaTime(_watch.elapsed),
                style: OrdoTypography.title.copyWith(
                  color: OrdoColors.onGraphite,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const SizedBox(width: OrdoSizes.minTouchTarget),
                  Semantics(
                    button: true,
                    label: recording
                        ? l10n.chatCircleStop
                        : l10n.chatCircleStart,
                    child: Pressable(
                      onPressed: _toggle,
                      child: Container(
                        width: 76,
                        height: 76,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: recording
                              ? OrdoColors.accent
                              : OrdoColors.danger,
                          border: Border.all(
                            color: OrdoColors.onGraphite,
                            width: 4,
                          ),
                        ),
                        child: recording
                            ? const Icon(
                                OrdoIcons.arrowUpward,
                                color: OrdoColors.graphite,
                                size: 32,
                              )
                            : null,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.chatCircleFlip,
                    // Во время съёмки камера не меняется: запись оборвалась бы.
                    onPressed: recording || camera == null
                        ? null
                        : () => _open(
                            camera.description.lensDirection ==
                                    CameraLensDirection.back
                                ? CameraLensDirection.front
                                : CameraLensDirection.back,
                          ),
                    icon: const Icon(
                      OrdoIcons.cameraswitchOutlined,
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OrdoSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
