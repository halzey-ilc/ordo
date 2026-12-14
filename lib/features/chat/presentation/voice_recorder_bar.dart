import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Записанное голосовое: файл ещё лежит во временной папке.
final class VoiceNote {
  const new({required this.bytes, required this.duration, required this.wave});

  final Uint8List bytes;
  final Duration duration;
  final List<int> wave;
}

/// Сжимает замеры громкости в [bars] столбиков от 4 до 100.
List<int> waveBars(List<double> levels, {int bars = 32}) {
  if (levels.isEmpty) return const [];
  return [
    for (var i = 0; i < bars; i++)
      () {
        final from = i * levels.length ~/ bars;
        final to = max(from + 1, (i + 1) * levels.length ~/ bars);
        final peak = levels.sublist(from, to).reduce(max);
        return (peak * 100).round().clamp(4, 100);
      }(),
  ];
}

/// Полоса записи вместо поля ввода: идёт сразу, как открылась. Слева
/// удалить, справа кружок и отправка.
class VoiceRecorderBar extends StatefulWidget {
  const new({
    required this.onSend,
    required this.onCancel,
    required this.onCircle,
    this.palette = ChatPalette.mint,
    super.key,
  });

  final ValueChanged<VoiceNote> onSend;
  final VoidCallback onCancel;

  /// Переключиться на видео-кружок. `null` — кружка нет (инкогнито).
  final VoidCallback? onCircle;
  final ChatPalette palette;

  @override
  State<VoiceRecorderBar> createState() => _VoiceRecorderBarState();
}

class _VoiceRecorderBarState extends State<VoiceRecorderBar> {
  /// Дольше не пишем: файл не должен висеть в очереди на слабой сети.
  static const _limit = Duration(minutes: 5);

  final _recorder = AudioRecorder();
  final _watch = Stopwatch();
  final _levels = <double>[];
  StreamSubscription<Amplitude>? _volume;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    // Safari пишет в формате, который телефоны команды не откроют.
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fail());
      return;
    }
    try {
      if (!await _recorder.hasPermission()) return _fail();
      final dir = await getTemporaryDirectory();
      final name = DateTime.now().microsecondsSinceEpoch;
      await _recorder.start(
        // Речь разборчива и в моно 32 кбит/с: минута — около 250 КБ.
        const RecordConfig(bitRate: 32000, sampleRate: 22050, numChannels: 1),
        path: '${dir.path}/voice-$name.m4a',
      );
      if (!mounted) return;
      _watch.start();
      unawaited(HapticFeedback.mediumImpact());
      _volume = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 100))
          .listen((a) {
            // dBFS от -45 (тишина) до 0 (громко) в долю от 0 до 1.
            _levels.add(((a.current + 45) / 45).clamp(0.0, 1.0));
            if (_watch.elapsed >= _limit) unawaited(_send());
            if (mounted) setState(() {});
          });
    } on Object catch (e) {
      debugPrint('Запись голоса: $e');
      _fail();
    }
  }

  void _fail() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.chatVoiceFailed)));
    widget.onCancel();
  }

  Future<void> _send() async {
    if (_closing) return;
    _closing = true;
    _watch.stop();
    await _volume?.cancel();
    final path = await _recorder.stop();
    // Случайное касание: в полсекунды ничего не скажешь.
    if (path == null || _watch.elapsed < const Duration(milliseconds: 500)) {
      if (mounted) widget.onCancel();
      return;
    }
    final file = File(path);
    final note = VoiceNote(
      bytes: await file.readAsBytes(),
      duration: _watch.elapsed,
      wave: waveBars(_levels),
    );
    await file.delete();
    if (mounted) widget.onSend(note);
  }

  @override
  void dispose() {
    unawaited(_volume?.cancel());
    unawaited(() async {
      // cancel удаляет недописанный файл.
      if (!_closing) await _recorder.cancel();
      await _recorder.dispose();
    }());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = widget.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.bar,
        border: Border(top: BorderSide(color: palette.line, width: 0.5)),
      ),
      padding: const EdgeInsets.all(OrdoSpacing.sm),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.chatVoiceCancel,
            onPressed: widget.onCancel,
            icon: const Icon(OrdoIcons.deleteOutline, color: OrdoColors.danger),
          ),
          const Icon(OrdoIcons.circle, size: 10, color: OrdoColors.danger),
          const SizedBox(width: OrdoSpacing.sm),
          SizedBox(
            width: 44,
            child: Text(
              mediaTime(_watch.elapsed),
              style: OrdoTypography.label.copyWith(color: palette.text),
            ),
          ),
          Expanded(
            child: SizedBox(
              height: 32,
              child: CustomPaint(
                painter: WavePainter(
                  bars: [
                    for (final v in _levels.skip(max(0, _levels.length - 40)))
                      (v * 100).round().clamp(4, 100),
                  ],
                  color: palette.action,
                  played: 1,
                  dim: palette.dim,
                ),
              ),
            ),
          ),
          if (widget.onCircle != null)
            IconButton(
              tooltip: l10n.chatCircleRecord,
              onPressed: widget.onCircle,
              icon: Icon(OrdoIcons.videocamOutlined, color: palette.action),
            ),
          IconButton.filled(
            tooltip: l10n.chatVoiceSend,
            onPressed: _send,
            style: IconButton.styleFrom(
              backgroundColor: OrdoColors.accent,
              foregroundColor: OrdoColors.graphite,
              minimumSize: const Size.square(OrdoSizes.controlSmall),
            ),
            icon: const Icon(OrdoIcons.arrowUpward),
          ),
        ],
      ),
    );
  }
}

/// «0:12».
String mediaTime(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Столбики громкости; доля [played] слева закрашена.
class WavePainter extends CustomPainter {
  const new({
    required this.bars,
    required this.color,
    required this.dim,
    required this.played,
  });

  final List<int> bars;
  final Color color;
  final Color dim;
  final double played;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    const step = 4.5;
    final count = min(bars.length, size.width ~/ step);
    final paint = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final h = size.height * bars[i] / 100;
      paint.color = i / count < played ? color : dim;
      final x = i * step + 1.5;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WavePainter old) =>
      old.played != played || old.bars != bars || old.color != color;
}
