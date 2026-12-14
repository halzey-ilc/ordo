import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/platform/platform_files.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Файл с телефона или из хранилища; нет связи — говорим об этом.
Future<File?> fetchMedia(
  BuildContext context,
  WidgetRef ref,
  String path,
) async {
  final file = await ref.read(chatPhotoStoreProvider).file(path);
  if (file == null && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).chatMediaOffline)),
      );
  }
  return file;
}

/// Что сейчас звучит: новое голосовое или кружок останавливает прежнее.
final playingMedia = ValueNotifier<String?>(null);

/// Голосовое: кнопка, столбики громкости, длительность.
class VoiceView extends ConsumerStatefulWidget {
  const new({required this.file, required this.palette, super.key});

  final ChatFile file;
  final ChatPalette palette;

  @override
  ConsumerState<VoiceView> createState() => _VoiceViewState();
}

class _VoiceViewState extends ConsumerState<VoiceView> {
  // Плеер создаём по касанию: в длинной переписке голосовых десятки.
  AudioPlayer? _player;
  Duration _position = Duration.zero;
  bool _on = false;

  @override
  void initState() {
    super.initState();
    playingMedia.addListener(_other);
  }

  void _other() {
    if (_on && playingMedia.value != widget.file.path) unawaited(_pause());
  }

  Future<void> _pause() async {
    await _player?.pause();
    if (mounted) setState(() => _on = false);
  }

  Future<void> _toggle() async {
    if (_on) return await _pause();
    final file = await fetchMedia(context, ref, widget.file.path);
    if (file == null || !mounted) return;
    playingMedia.value = widget.file.path;
    setState(() => _on = true);
    final player = _player;
    if (player != null && _position > Duration.zero) {
      return await player.resume();
    }
    if (player == null) {
      final created = _player = AudioPlayer();
      created.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      });
      created.onPlayerComplete.listen((_) {
        if (!mounted) return;
        setState(() {
          _on = false;
          _position = Duration.zero;
        });
      });
    }
    await _player!.play(
      kIsWeb
          ? UrlSource('${mediaUri(file, 'audio/mp4')}', mimeType: 'audio/mp4')
          : DeviceFileSource(file.path),
    );
  }

  @override
  void dispose() {
    playingMedia.removeListener(_other);
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = widget.file.duration ?? Duration.zero;
    final palette = widget.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filled(
          tooltip: _on ? l10n.chatVoicePause : l10n.chatVoicePlay,
          onPressed: _toggle,
          style: IconButton.styleFrom(
            backgroundColor: palette.action,
            foregroundColor: palette.bar,
            minimumSize: const Size.square(OrdoSizes.controlSmall),
          ),
          icon: Icon(_on ? OrdoIcons.pause : OrdoIcons.playArrow),
        ),
        const SizedBox(width: OrdoSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 144,
              height: 24,
              child: CustomPaint(
                painter: WavePainter(
                  // Запись без замеров рисуем ровной линией.
                  bars: widget.file.wave.isEmpty
                      ? List.filled(32, 12)
                      : widget.file.wave,
                  color: palette.action,
                  dim: palette.action.withValues(alpha: 0.35),
                  played: total == Duration.zero
                      ? 0
                      : _position.inMilliseconds / total.inMilliseconds,
                ),
              ),
            ),
            Text(
              mediaTime(_position > Duration.zero ? _position : total),
              style: OrdoTypography.caption.copyWith(color: palette.dim),
            ),
          ],
        ),
      ],
    );
  }
}

/// Тёмная капсула поверх видео: время и галочки.
class MediaPill extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: OrdoColors.scrim,
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.sm,
        vertical: OrdoSpacing.xxs,
      ),
      child: child,
    ),
  );
}

/// Документ: название и размер. Касание открывает его в другой программе.
class FileView extends ConsumerWidget {
  const new({required this.file, required this.palette, super.key});

  final ChatFile file;
  final ChatPalette palette;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final local = await fetchMedia(context, ref, file.path);
    if (local == null) return;
    final type = uploadTypes[file.path.split('.').last];
    await SharePlus.instance.share(
      ShareParams(
        files: [
          if (kIsWeb)
            XFile.fromData(await local.readAsBytes(), mimeType: type)
          else
            XFile(local.path, mimeType: type),
        ],
        fileNameOverrides: [?file.name],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final size = file.size;
    return InkWell(
      onTap: () => unawaited(_open(context, ref)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OrdoIconTile(OrdoIcons.descriptionOutlined),
          const SizedBox(width: OrdoSpacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name ?? l10n.chatAttachFile,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.label.copyWith(color: palette.text),
                ),
                if (size != null)
                  Text(
                    size < 1024 * 1024
                        ? l10n.chatFileSizeKb((size / 1024).ceil())
                        : l10n.chatFileSize(
                            (size / 1024 / 1024)
                                .toStringAsFixed(1)
                                .replaceAll('.', ','),
                          ),
                    style: OrdoTypography.caption.copyWith(color: palette.dim),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Карточка счёта или паспорта: подпись, название, строки.
class DocumentCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.title,
    required this.palette,
    this.lines = const [],
    this.amount,
    super.key,
  });

  final IconData icon;
  final String label;
  final String title;
  final List<String> lines;
  final String? amount;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: palette.action),
          const SizedBox(width: OrdoSpacing.xs),
          Text(
            label,
            style: OrdoTypography.footnote.copyWith(
              color: palette.action,
              fontWeight: OrdoTypography.semibold,
            ),
          ),
        ],
      ),
      const SizedBox(height: OrdoSpacing.xs),
      Text(title, style: OrdoTypography.label.copyWith(color: palette.text)),
      for (final line in lines)
        Text(line, style: OrdoTypography.footnote.copyWith(color: palette.dim)),
      if (amount case final amount?)
        Text(
          amount,
          style: OrdoTypography.title.copyWith(color: palette.action),
        ),
    ],
  );
}
