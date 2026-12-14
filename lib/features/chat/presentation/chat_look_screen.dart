import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:ordo/features/chat/presentation/chat_backdrop.dart';
import 'package:ordo/features/chat/presentation/chat_look_parts.dart';
import 'package:ordo/features/chat/presentation/chat_look_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String tintName(AppLocalizations l10n, ChatTint tint) => switch (tint) {
  ChatTint.mint => l10n.lookTintMint,
  ChatTint.sky => l10n.lookTintSky,
  ChatTint.lavender => l10n.lookTintLavender,
  ChatTint.rose => l10n.lookTintRose,
  ChatTint.apricot => l10n.lookTintApricot,
  ChatTint.sand => l10n.lookTintSand,
  ChatTint.night => l10n.lookTintNight,
};

String _patternName(AppLocalizations l10n, ChatPattern pattern) =>
    switch (pattern) {
      ChatPattern.things => l10n.lookPatternThings,
      ChatPattern.ornament => l10n.lookPatternOrnament,
      ChatPattern.waves => l10n.lookPatternWaves,
      ChatPattern.stars => l10n.lookPatternStars,
      ChatPattern.dots => l10n.lookPatternDots,
      ChatPattern.plain => l10n.lookPatternPlain,
    };

/// Оформление переписки: сверху живой образец, под ним цвет, фон, размер
/// текста и форма сообщений. Всё применяется сразу, кнопки «Сохранить» нет.
class ChatLookScreen extends ConsumerStatefulWidget {
  const new({this.chatId, super.key});

  /// Открыли из чата: можно настроить только его.
  final String? chatId;

  static Future<void> open(BuildContext context, {String? chatId}) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => ChatLookScreen(chatId: chatId)),
      );

  @override
  ConsumerState<ChatLookScreen> createState() => _ChatLookScreenState();
}

class _ChatLookScreenState extends ConsumerState<ChatLookScreen> {
  late bool _onlyThis =
      widget.chatId != null &&
      ref.read(chatLooksModelProvider).own.containsKey(widget.chatId);

  void _put(ChatLook look) {
    unawaited(HapticFeedback.selectionClick());
    unawaited(
      ref
          .read(chatLooksModelProvider.notifier)
          .put(look, chatId: _onlyThis ? widget.chatId : null),
    );
  }

  void _scope({required bool onlyThis}) {
    final model = ref.read(chatLooksModelProvider.notifier);
    final chatId = widget.chatId!;
    setState(() => _onlyThis = onlyThis);
    unawaited(
      onlyThis
          ? model.put(ref.read(chatLooksModelProvider).common, chatId: chatId)
          : model.reset(chatId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final looks = ref.watch(chatLooksModelProvider);
    final look = _onlyThis ? looks.of(widget.chatId) : looks.common;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lookTitle),
        actions: [
          if (look != const ChatLook())
            TextButton(
              onPressed: () => _put(const ChatLook()),
              child: Text(l10n.lookReset),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: LookSample(look: look),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(
                top: OrdoSpacing.md,
                bottom: OrdoSpacing.xl,
              ),
              children: [
                if (widget.chatId != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrdoSpacing.screen,
                    ),
                    child: OrdoSegmentedControl(
                      segments: [
                        OrdoSegment(value: false, label: l10n.lookAllChats),
                        OrdoSegment(value: true, label: l10n.lookThisChat),
                      ],
                      selected: _onlyThis,
                      onChanged: (value) => _scope(onlyThis: value),
                    ),
                  ),
                OrdoSectionHeader(l10n.lookTint),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrdoSpacing.screen,
                    ),
                    children: [
                      for (final tint in ChatTint.values)
                        LookChoice(
                          label: tintName(l10n, tint),
                          on: look.tint == tint,
                          onTap: () => _put(look.copyWith(tint: tint)),
                          child: TintSwatch(chatTintPalette(tint)),
                        ),
                    ],
                  ),
                ),
                OrdoSectionHeader(l10n.lookPattern),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrdoSpacing.screen,
                    ),
                    children: [
                      for (final pattern in ChatPattern.values)
                        LookChoice(
                          label: _patternName(l10n, pattern),
                          on: look.pattern == pattern,
                          onTap: () => _put(look.copyWith(pattern: pattern)),
                          child: CustomPaint(
                            painter: ChatPatternPainter(
                              chatTintPalette(look.tint),
                              pattern,
                              scale: 0.62,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                OrdoSectionHeader(l10n.lookText),
                TextSizeSlider(
                  size: look.textSize,
                  onChanged: (size) => _put(look.copyWith(textSize: size)),
                ),
                OrdoSectionHeader(l10n.lookCorners),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.screen,
                  ),
                  child: OrdoSegmentedControl(
                    segments: [
                      OrdoSegment(
                        value: ChatCorners.soft,
                        label: l10n.lookCornersSoft,
                      ),
                      OrdoSegment(
                        value: ChatCorners.medium,
                        label: l10n.lookCornersMedium,
                      ),
                      OrdoSegment(
                        value: ChatCorners.strict,
                        label: l10n.lookCornersStrict,
                      ),
                    ],
                    selected: look.corners,
                    onChanged: (c) => _put(look.copyWith(corners: c)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OrdoSpacing.xl,
                    OrdoSpacing.lg,
                    OrdoSpacing.xl,
                    0,
                  ),
                  child: Text(
                    l10n.lookNote,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
