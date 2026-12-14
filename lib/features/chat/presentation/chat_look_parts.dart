import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:ordo/features/chat/presentation/chat_backdrop.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Живой образец: те же пузыри, что и в переписке.
class LookSample extends StatelessWidget {
  const new({required this.look, super.key});

  final ChatLook look;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = ChatSkin.of(look);
    final at = DateTime(2026, 1, 1, 14, 20);
    ChatMessage message(
      String id,
      String body, {
      bool mine = false,
      Map<ChatReaction, int> reactions = const {},
    }) => ChatMessage(
      id: id,
      chatId: '',
      senderId: mine ? 'me' : 'other',
      body: body,
      createdAt: at,
      mine: mine,
      reactions: reactions,
      myReaction: reactions.keys.firstOrNull,
    );
    return ClipRRect(
      borderRadius: OrdoRadii.xlAll,
      child: SizedBox(
        height: 244,
        child: ChatBackdrop(
          skin: skin,
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(OrdoSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChatBubble(
                      message: message('1', l10n.lookSampleAsk),
                      showName: false,
                      skin: skin,
                    ),
                    ChatBubble(
                      message: message('2', l10n.lookSampleAnswer, mine: true),
                      showName: false,
                      read: true,
                      skin: skin,
                      last: false,
                    ),
                    ChatBubble(
                      message: message(
                        '3',
                        l10n.lookSampleHold,
                        mine: true,
                        reactions: const {ChatReaction.heart: 1},
                      ),
                      showName: false,
                      read: true,
                      skin: skin,
                      first: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Плитка выбора: рисунок и подпись. Выбранная обведена и отмечена.
class LookChoice extends StatelessWidget {
  const new({
    required this.label,
    required this.on,
    required this.onTap,
    required this.child,
    super.key,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: OrdoSpacing.md),
    child: Semantics(
      selected: on,
      child: Pressable(
        semanticLabel: label,
        onPressed: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              AnimatedContainer(
                duration: OrdoMotion.of(context, OrdoMotion.fast),
                curve: OrdoMotion.curve,
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: OrdoRadii.lgAll,
                  border: Border.all(
                    color: on ? OrdoColors.primary : OrdoColors.transparent,
                    width: 2.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: OrdoRadii.mdAll,
                  child: SizedBox.expand(child: child),
                ),
              ),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrdoTypography.caption.copyWith(
                  color: on ? OrdoColors.primary : OrdoColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Тема в миниатюре: фон и два пузыря.
class TintSwatch extends StatelessWidget {
  const new(this.palette, {super.key});

  final ChatPalette palette;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: palette.backdrop),
    child: Padding(
      padding: const EdgeInsets.all(OrdoSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: OrdoSpacing.xs,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 32,
              height: 16,
              decoration: BoxDecoration(
                color: palette.other,
                borderRadius: OrdoRadii.pillAll,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 36,
              height: 16,
              decoration: BoxDecoration(
                gradient: palette.mineGradient,
                borderRadius: OrdoRadii.pillAll,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class TextSizeSlider extends StatelessWidget {
  const new({required this.size, required this.onChanged, super.key});

  final double size;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    const sizes = ChatLook.textSizes;
    final at = sizes.indexOf(size);
    Widget letter(double size) => ExcludeSemantics(
      child: SizedBox(
        width: 28,
        child: Text(
          'А',
          textAlign: TextAlign.center,
          style: OrdoTypography.head.copyWith(fontSize: size),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
      ),
      child: Row(
        children: [
          letter(sizes.first),
          Expanded(
            child: Slider(
              value: (at < 0 ? 2 : at).toDouble(),
              max: (sizes.length - 1).toDouble(),
              divisions: sizes.length - 1,
              activeColor: OrdoColors.primary,
              inactiveColor: OrdoColors.surfaceSunken,
              semanticFormatterCallback: (v) =>
                  sizes[v.round()].round().toString(),
              onChanged: (v) {
                final next = sizes[v.round()];
                if (next != size) onChanged(next);
              },
            ),
          ),
          letter(sizes.last),
        ],
      ),
    );
  }
}
