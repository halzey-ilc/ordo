import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/platform/platform_files.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_media.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:video_player/video_player.dart';

/// Видео-кружок. В переписке он небольшой; касание включает звук и
/// вырастает почти на всю ширину, в конце сам уменьшается.
class CircleView extends ConsumerStatefulWidget {
  const new({required this.file, required this.time, super.key});

  final ChatFile file;

  /// Время и галочки поверх кружка.
  final Widget time;

  @override
  ConsumerState<CircleView> createState() => _CircleViewState();
}

class _CircleViewState extends ConsumerState<CircleView> {
  static const _small = 176.0;
  static const _large = 340.0;

  /// Сколько кружков держат открытое видео ради кадра-превью: у дешёвого
  /// телефона мало аппаратных декодеров.
  static const _maxPreviews = 3;
  static int _previews = 0;

  VideoPlayerController? _video;
  bool _previewing = false;
  bool _opening = false;

  /// Вырос: играет или стоит на паузе.
  bool _big = false;

  @override
  void initState() {
    super.initState();
    playingMedia.addListener(_other);
    unawaited(_preview());
  }

  /// Первый кадр вместо серого круга — только из уже скачанного файла.
  Future<void> _preview() async {
    if (_previews >= _maxPreviews) return;
    final file = ref.read(chatPhotoStoreProvider).peek(widget.file.path);
    if (file == null) return;
    _previews++;
    _previewing = true;
    await _open(file);
  }

  Future<VideoPlayerController?> _open(File file) async {
    if (_opening) return null;
    _opening = true;
    final video = kIsWeb
        ? VideoPlayerController.networkUrl(mediaUri(file, 'video/mp4'))
        : VideoPlayerController.file(file);
    try {
      await video.initialize();
    } on Object catch (e) {
      debugPrint('Кружок не открылся: $e');
      await video.dispose();
      _opening = false;
      return null;
    }
    _opening = false;
    if (!mounted) {
      await video.dispose();
      return null;
    }
    setState(() => _video = video..addListener(_tick));
    return video;
  }

  void _other() {
    if (!_big || playingMedia.value == widget.file.path) return;
    unawaited(_video?.pause());
    setState(() => _big = false);
  }

  void _tick() {
    if (!mounted) return;
    final video = _video;
    if (_big && video != null && video.value.isCompleted) {
      _big = false;
      playingMedia.value = null;
      unawaited(video.seekTo(Duration.zero));
    }
    setState(() {});
  }

  Future<void> _toggle() async {
    var video = _video;
    if (video == null) {
      final file = await fetchMedia(context, ref, widget.file.path);
      if (file == null || !mounted) return;
      video = await _open(file);
      if (video == null) return;
    }
    if (video.value.isPlaying) return await video.pause();
    playingMedia.value = widget.file.path;
    setState(() => _big = true);
    _keepVisible();
    await video.play();
  }

  /// Выросший кружок не должен уйти за край: подкручиваем переписку.
  void _keepVisible() => Future<void>.delayed(OrdoMotion.base, () {
    if (!mounted || !_big) return;
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(
        context,
        duration: OrdoMotion.fast,
        curve: OrdoMotion.curve,
        alignmentPolicy: policy,
      );
    }
  });

  @override
  void dispose() {
    playingMedia.removeListener(_other);
    if (_previewing) _previews--;
    unawaited(_video?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final video = _video;
    final value = video?.value;
    final playing = value?.isPlaying ?? false;
    final total = widget.file.duration ?? value?.duration ?? Duration.zero;
    final position = value?.position ?? Duration.zero;
    final duration = OrdoMotion.of(context, OrdoMotion.base);
    return LayoutBuilder(
      builder: (context, box) {
        final size = _big ? math.min(_large, box.maxWidth) : _small;
        return Semantics(
          button: true,
          label: playing ? l10n.chatCirclePause : l10n.chatCirclePlay,
          child: GestureDetector(
            onTap: _toggle,
            child: AnimatedContainer(
              duration: duration,
              curve: OrdoMotion.curve,
              width: size,
              height: size,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(OrdoSpacing.sm - 2),
                    child: RepaintBoundary(
                      child: ClipOval(
                        child: video == null
                            ? const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment(-0.1, -0.2),
                                    radius: 0.7,
                                    colors: [
                                      OrdoColors.offline,
                                      OrdoColors.graphite,
                                    ],
                                  ),
                                ),
                              )
                            : FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox.fromSize(
                                  size: value!.size,
                                  child: VideoPlayer(video),
                                ),
                              ),
                      ),
                    ),
                  ),
                  // Кольцо времени появляется, только когда кружок смотрят.
                  AnimatedOpacity(
                    opacity: _big ? 1 : 0,
                    duration: duration,
                    child: CustomPaint(
                      painter: _RingPainter(
                        total == Duration.zero
                            ? 0
                            : (position.inMilliseconds / total.inMilliseconds)
                                  .clamp(0.0, 1.0),
                      ),
                    ),
                  ),
                  Center(
                    child: AnimatedOpacity(
                      opacity: playing ? 0 : 1,
                      duration: OrdoMotion.of(context, OrdoMotion.fast),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: OrdoColors.scrim,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          OrdoIcons.playArrowRounded,
                          size: 32,
                          color: OrdoColors.onGraphite,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: OrdoSpacing.sm,
                    bottom: OrdoSpacing.xs,
                    child: MediaPill(
                      child: Text(
                        // Сколько осталось, пока играет.
                        mediaTime(_big ? total - position : total),
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.onGraphite,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: OrdoSpacing.sm,
                    bottom: OrdoSpacing.xs,
                    child: MediaPill(child: widget.time),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Тонкое кольцо: сколько уже просмотрено.
class _RingPainter extends CustomPainter {
  const new(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = OrdoColors.surface.withValues(alpha: 0.55);
    canvas.drawOval(rect, paint);
    if (progress == 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      paint..color = OrdoColors.primary,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
